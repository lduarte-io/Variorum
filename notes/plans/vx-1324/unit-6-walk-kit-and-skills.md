# VX-1324 UNIT 6 — the walk kit and the skills (VX-1332, VX-1310, VX-1333)

**NOT DONE (first line, kept current):** PAUSED at the coordinator's word mid-piece 3 (VX-1333: verdict settled — nothing built; its record section owed, see LIVE STATUS row 3); piece 4 (the window plan) NOT-STARTED. Piece 1 is done (`9e534552f`); piece 2 (VX-1310) is done headless — **NOT TESTED LIVE: no walk ran**, and `first-run-walk.sh --self-test` is owed after the QUIET (it compiles the words guard). The session runs under a QUIET: no `xcodebuild`, `swift build`, `swift test` or `swiftc`, nothing on the stage, no pointer, key or capture tool.

The brief is `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 6 BRIEF; its BINDING PRINCIPLES, A-1324-10, A-1324-15, the review foci and the ENVIRONMENT TRAPS bind. Evidence classes on every claim: **MEASURED** (a named run, here only shell and Python cases over shims) · **TRACED** (code read by me) · **READING** (not yet shown) · **PENDING** (a window or a compile owes it).

**Runs I started that are still alive:** none. **Reverts in flight:** none. **The real stage (`~/.variorum`):** never claimed, renewed or released by this session.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading, myself: CLAUDE.md and its canon; the plan whole; `notes/SessionResiliencyProtocol.md`; the three skills whole; `notes/plans/vx-1321-dec-11-sitting.md`; `notes/plans/vx-1260/unit-3-active-host.md` PIECE 5 and THE FINAL TREE; `notes/handoffs/coordinator-2026-12-06-handoff.md`; `notes/KnownFlakes.md`; `Tools/hosted-run --help` and unit 3's record; the two kept comment strippers; `Tools/WalkKit/` whole (`README.md`, `words-guard.swift`, `first-run-walk.sh`, `castle-walk-lib.zsh`, `guard.sh`, both pins); `Tools/VisualWalk/helpers/vis-ax.swift` and `Tools/VisualWalk/lib.zsh`'s press helper; `notes/plans/vx-1202-docs-and-comment-pass.md` (FOUND BY THE RUN, the `vis-ax` lines); `notes/plans/fixes/vx-623-ladder-round1.md` (the MAJOR, the answers, the final call, the fixes); `notes/plans/vx-1086-execution-plan.md`, "BATCH 2's WALK"; the tickets VX-1332, VX-1333, VX-1310, VX-658, VX-706, VX-741 (read only) | DONE |
| 1 | Piece 1 — VX-1332: the skills' new lines beside her four gate lines, and the comment-only waiver script with its pins | DONE (`9e534552f`) — `Tools/comment-only` and `Tools/comment-only-pins.zsh`: "comment-only pins: 0 failing of 21", "comment-only mutants: 14 of 14 went red"; the same seven lines in the three skills, the identity check below |
| 2 | Piece 2 — VX-1310: the trace of `vis-ax … press`'s exits and what the helpers do with each; the fix; its headless pin | DONE (this commit) — `press-exit-two: 0 failing of 9`; red on the pre-fix helpers, 4 failing of 9 (the exit-2 and other-exit cases). NOT TESTED LIVE. **PENDING after the QUIET:** `zsh Tools/WalkKit/first-run-walk.sh --self-test` (it compiles `words-guard.swift`; not run here — the brief forbids running the walk scripts, and the harness refused it) |
| 3 | Piece 3 — VX-1333: the trace of the words guard's reads; the exception or the options (A-1324-15) | IN-PROGRESS (WIP, paused at the coordinator's word) — the trace is done in my context and its VERDICT is settled: **the trace cannot show it — NOTHING BUILT** (a `.failure` answer carries no content; the app's own pattern, `PostDetailView.swift:906–917`, makes a field's accessibility label the only road to drawn words, and nothing stops the same on a text area; today no text area in the Mac app carries an app-set label — five `NSTextView` subclasses and one vertical `TextField("")`). DONE in this commit: the README workaround (the `words-guard` bullet; the step-0 trap bullet corrected in place) and the text-free locator probe `notes/plans/vx-1324/probes/u6-ax-locator.swift.txt` (written, not compiled). **What remains:** this record's PIECE 3 section — the attribute table (windows · value · title · description · children read; role, placeholder, help not read), the failing answer (`AXDescription` -25200 on the quick-entry `AXTextArea`, VX-1333's probe; F-CW-1's checkbox half not seen on 2026-12-13), the argument, the three options for her (A: the app's text views answer their own label — app code, the editor seam for two of them; B: the narrow guard exception, PROVISIONAL, with its residual risk; C: as is, the README workaround), which tickets each would close (VX-1333, VX-741, VX-658; VX-706's text-area half); and FOR THE ORCHESTRATOR: the Castle walk's inline fail-open words guard (`castle-walk-lib.zsh:79–104`), and the quick-entry box's failing description as an app finding (S-6) |
| 4 | Piece 4 — the WINDOW PLAN for the guard's one look | NOT-STARTED |
| 5 | Close: `zsh -n` clean, the scripts executable, the fence re-checked, nothing outside `Tools/`, the three skills and this record | NOT-STARTED |

## THE FENCE (A-1324-4)

Before the first edit (2026-12-13, after `git fetch origin`): `git diff --name-only origin/main...origin/<branch>` for `vx-1170-takes-compare-follow-ups`, `vx-1186-tag-fold` and `vx-1232-lanes-tags-polish-2` — none changes a file under `Tools/` or `.claude/skills/`. No tag-delete build branch exists on origin. **YIELDED: none.**

## PIECE 1 — VX-1332: THE SKILLS' LINES AND THE COMMENT-ONLY WAIVER

**The sources, read (TRACED):** the ticket VX-1332 names four points and where each comes from. The gate's shape — agreed at the Dec 11 sitting (R-1321-3: "A merge gate runs with the test app in front when she is away and in the background when she is at the Pro; one in-front run on main at the wave's end"), the proposed line and "How a gate reads it" in `notes/plans/vx-1260/unit-3-active-host.md`, PIECE 5, the background-only test in THE FINAL TREE (R-1321-3 again: "the popover test runs in the background only"). The conditions for a known-issue mark — the Dec 6 coordinator's call (`notes/handoffs/coordinator-2026-12-06-handoff.md`, checklist item 3), which R-1321-3 lets stand. The runner that releases its own claim and the comment-only waiver script, with the crash-report rule — that handoff's Process notes, PROPOSED (no ruling of hers names them; A-1324-2 and A-1324-7 are the architect's).

### `Tools/comment-only` (the waiver as one command)

`Tools/comment-only [--base <rev>] [--tip <rev>] [--] <path>...` — read-only (git `rev-parse`, `merge-base`, `ls-tree`, `diff`, `show`); its header is its `--help`. The tip defaults to HEAD, the base to the merge-base of `origin/main` and the tip. Every file `git diff --name-status --no-renames` lists under the paths gets one line — SAME, DIFFERS (with the first place the code parts), ADDED, DELETED, TYPE CHANGED, NOT SWIFT or UNREADABLE — and the answer, "comment-only: YES — …" (exit 0) or "comment-only: NO — …" naming every file that is not (exit 1); usage is exit 2, and a path that names nothing at either end is refused there, so a typo never reads as "nothing changed".

**What it compares (built from the kept `notes/plans/vx-1261/probes/comment-strip.py.txt`, and what changed from it):** the file's code — comments removed (`//` to its newline; `/* */` with nesting), every literal kept byte for byte. Kept from the strip probe: string literals with raw delimiters, multi-line, escapes and interpolations followed. Added, each because the old one could be fooled or could fail: **extended regex literals** (`#/…/#`, which may hold `//`) and **bare regex literals** (`/…/`, recognised where Swift expects an operand — after an operator, an opening bracket, a comma or colon, a keyword, or at a line's start — so `x/2 // half` stays a division and a comment); a **belt**: a `\` just before a comment's opening outside every literal makes the file UNREADABLE (that is a regex literal the stripper did not recognise, and reading on could open a "block comment" that hides code); **newlines kept distinct** (a whitespace run holding a newline becomes one newline, a block comment spanning lines too — the old probe folded every run to a space, so joining two lines with no token changed, which Swift reads differently, compared equal); **the code's leading and trailing whitespace dropped** (a header comment added above `import` is comment-only); a comment inside an interpolation → UNREADABLE (never guessed); a file present at only one end, a non-Swift change or a changed file type → never comment-only. It says in its help what it does not cover: a source scan or a wording pin reads comments, so those suites still run.

**The pins (MEASURED, shell and Python only, in throwaway git repositories under a temporary folder; nothing else read or written):** `zsh Tools/comment-only-pins.zsh` → "comment-only pins: 0 failing of 21 (under: …/Tools/comment-only)", about 2.6 s. The cases: a comment-only change of every kind (a header added, a doc and a block comment edited, a nested comment's tail edited, a line comment added, trailing comments beside `x /= 2` and `x/2` edited, a footer added) → YES; a changed string literal that looks like a line comment → NO, DIFFERS by name; a changed raw string holding `/* */` → NO; a changed line of code → NO; code moved inside a nested comment's outer edge → NO; an added file (holding only a comment) → NO, ADDED; a deleted file → NO; a changed `.json` → NO, NOT SWIFT; a code change two lines below a bare regex holding `\/*` → NO, DIFFERS, and never YES; a code change after an extended regex holding `//` → NO; two lines joined with no token changed → NO; a comment inside an interpolation → NO, UNREADABLE; the default base (a throwaway `refs/remotes/origin/main`) named and used → YES; nothing changed under the paths → YES, said so; and the usage refusals (a path naming nothing, no path, a revision that does not resolve, no `origin/main` and no `--base`, an unknown option) → 2; `--help` run by the script's own first line.

**Red by construction (MEASURED):** `zsh Tools/comment-only-pins.zsh --mutants` → "comment-only mutants: 14 of 14 went red". Each mutant is the script with exact texts replaced (each must occur exactly once, else STALE — one did on the first run, `nesting-unread`, whose text occurred twice; it was made specific and went red), and the expectations it names must all FAIL against the copy:

| Mutant (the rule taken out) | Expectations that went red |
|---|---|
| `strings-unread` | `string`, `raw` (each read as a comment → YES) |
| `nesting-unread` | `yes` (a nested comment's tail edit read as code → NO) |
| `greedy-block-comment` (a block comment to the file's last `*/`) | `nested-edge` (the moved code hidden → YES) |
| `bare-regex-unread` | `bare-regex` (the belt answers UNREADABLE instead of DIFFERS) |
| `bare-regex-and-belt-unread` | `bare-regex`, `bare-regex-never-yes` (the hidden change reads YES — the belt's reason to exist) |
| `extended-regex-unread` | `extended-regex` (the `//` inside it hides the change → YES) |
| `newline-as-space` | `newline` (joined lines → YES) |
| `leading-whitespace-kept` | `yes` (an added header comment → NO) |
| `added-skipped` · `deleted-skipped` · `not-swift-skipped` | `added` · `deleted` · `not-swift` |
| `interpolation-comment-read` | `interpolation` (judged instead of UNREADABLE) |
| `default-base-ignored` | `default-base` |
| `missing-path-judged` | `missing-path` (a mistyped path read as "nothing changed" → YES) |

**On this repo (MEASURED, read-only):** the stripper reads all 2,905 tracked Swift files whole (no UNREADABLE), leaves no `//` or `/*` in any file's code, and forms 29 bare-regex spans — every one a real regex literal in a test (`notes/plans/vx-1324/probes/u6-comment-only-sweep.py.txt`; one holds a `"`, which the old strip probe could not have read). **Against the waiver the Dec 6 coordinator made by hand** (VX-1202's PR #70: base `git merge-base c767d17ac^1 c767d17ac^2`, tip `c767d17ac^2`): `Tools/comment-only … App/Variorum/Shared` → six SAME, "comment-only: YES — 6 changed Swift file(s), each identical with comments stripped" (the handoff: "Its six `App/Variorum/Shared/` files are comment-only"); over `.` → 268 SAME, and NO naming exactly `LifecycleFixture.swift` and `LifecycleProse.swift` among the Swift files (the handoff: "268 Swift files are identical with comments stripped; only the Castle walk's `LifecycleFixture.swift` and `LifecycleProse.swift` differ"), the rest being the notes, two `CLAUDE.md` files and the walk page.

### THE WORDS FOR HER (every sentence added to a skill, whole — PROVISIONAL until she has read them)

The same block, byte for byte, in `.claude/skills/run-phase/SKILL.md`, `.claude/skills/architect-phase/SKILL.md` and `.claude/skills/stage-coordinator/SKILL.md`, at the end of "Reading a gate", after the two run rules (VX-1268); nothing else in the three files changed (seven added lines each, none removed):

> What wave 1 settled about gates, beside the four lines (VX-1332):
>
> - **The gate's shape** (agreed, R-1321-3): a whole-Mac merge gate runs with the test app in front (`Tools/active-host` — it holds the screen and the keyboard for the whole run) while she is away from the Pro, and in the background while she is at it; when a wave's last effort has merged, one whole-Mac run on main runs with the test app in front. An in-front run counts only when its close says "verdict: held the front". A close that fails is a red by name, re-run and never called green; a refusal (`active-host: REFUSED`) means the app was never brought forward, and the run's hold fails by name. The tests the in-front road skips (`.disabled(if: ActiveHostRoad.requested, …)`) run in a normal-host pass beside it. The whole reading: `notes/plans/vx-1260/unit-3-active-host.md`, PIECE 5, and `Tools/active-host --help`.
> - **A known-issue mark a run adds at a gate** (agreed, R-1321-3) needs three things: a named mechanism; a matcher that admits only the traced state and fails on forced bad states; and the gate line naming the mark as added by the run.
> - **A long run releases its own claim** (proposed, `notes/handoffs/coordinator-2026-12-06-handoff.md`, Process notes): a whole-target run that is its claim's last stage act goes through `Tools/hosted-run --whole --claim <name>`, which releases the claim when the run ends, however it ends. The invocation convention is `Tools/assert-tests-ran --help`: `-collect-test-diagnostics never` goes on targeted runs only, never on a whole-target run or a merge gate (her call, VX-1315).
> - **The comment-only waiver is one command** (proposed, the same handoff): `Tools/comment-only <paths>` says whether every file changed under the paths over merge-base..tip is Swift whose code is identical with comments stripped, and names each file that is not. It speaks for compiled code only: a source scan or a wording pin reads comments, and still runs. Crash reports are counted by time across `DiagnosticReports/` and `DiagnosticReports/Retired/`, never by name.

Checked against the code each names (TRACED): the close's words are `zzzActiveHostCloseTests.swift`'s `"verdict: … held the front"`; `active-host`'s refusals print `active-host: REFUSED (<code>) — …`; the one trait reading `ActiveHostRoad.requested` is `TagColorEscapeTests.swift`'s; `Tools/hosted-run --help` and `Tools/assert-tests-ran --help` say what the third bullet says of them.

**The identity check (MEASURED; `notes/plans/vx-1324/probes/u6-gate-check.py.txt`, read-only — the "Reading a gate" section of each skill, heading to the next `## `, and her four numbered lines against `origin/main`'s):**

```
python3 -I notes/plans/vx-1324/probes/u6-gate-check.py.txt origin/main
ada3399a6dfb337b   22 lines  .claude/skills/run-phase/SKILL.md
ada3399a6dfb337b   22 lines  .claude/skills/architect-phase/SKILL.md
ada3399a6dfb337b   22 lines  .claude/skills/stage-coordinator/SKILL.md
the three sections byte-identical: True
her four lines in .claude/skills/run-phase/SKILL.md byte-identical to origin/main's: True
her four lines in .claude/skills/architect-phase/SKILL.md byte-identical to origin/main's: True
her four lines in .claude/skills/stage-coordinator/SKILL.md byte-identical to origin/main's: True
```
(Before the edit the three sections were byte-identical too: `97a2a68b60b4e991`, 15 lines each.)

**Decisions the brief did not make (FOR THE ORCHESTRATOR, below):** the name `Tools/comment-only` and Python for it; the default base; a non-Swift change counting as NOT comment-only; the sentence "It speaks for compiled code only: a source scan or a wording pin reads comments, and still runs" (a fact the tool cannot see past, added beside the proposal); "agreed"/"proposed" written into the skill lines with their sources.

**Machinery honesty:** `python3 -m py_compile` (a syntax check of the script) wrote a `Tools/__pycache__/` folder, untracked; deleted before the commit. The sweep probe now says to run with `-B`.

## PIECE 2 — VX-1310: A LANDED PRESS READ AS LANDED

**What `vis-ax … press` exits, and when (TRACED, `Tools/VisualWalk/helpers/vis-ax.swift`):** it walks the pid's windows breadth-first (at most 20,000 elements) for the first element whose AXTitle, AXDescription, AXPlaceholderValue or — a static text's — AXValue equals the label (case-insensitive; a prefix with `VIS_AX_PREFIX=1`), of the role asked (or any, `-`), right of `VIS_AX_MINX`, with a non-empty frame. On that match it prints `x y w h role`; with `press` it then exits `AXUIElementPerformAction(e, kAXPressAction) == .success ? 0 : 2` (`:42`); without `press`, 0. No match: 1 (`:48`). A pid that is not a number traps at `Int32(args[1])!` (`:12`) — a crash exit, neither 1 nor 2.

**Why a press that landed can exit 2 — and why one that did not can too (TRACED from the API's shape and the repo's two sightings; the AX error code was never captured):** `AXUIElementPerformAction` is one synchronous round trip to the app, and its result is the app's answer or the client's. A press whose handler outlives the messaging timeout, or opens a modal before the reply goes back, answers `.cannotComplete` after it has acted; a control its own press destroys (a sheet's Done or Close) can answer `.invalidUIElement` (READING — the VX-1166 walk saw a landed press exit 2 and recorded no code; vis-ax prints none). And the other way: a SwiftUI button that refuses the press answers non-success without acting — MEASURED once, `Tools/VisualWalk/scenarios.zsh:942–944` ("`AXUIElementPerformAction` failed, the scope unmoved"). **So exit 2 says "found and pressed, the call answered an error" and nothing about whether the press landed; only its effect does.** Exit 1 is the one exit that means no such control.

**What the helpers did with each exit (TRACED, the pre-fix tree):** `first-run-walk.sh`'s `press` (`… press >/dev/null || stop "no control labelled '$1' on screen"`) and `castle-walk-lib.zsh`'s `wk_press` (`… || { wk_stop "no control labelled '$1' on screen"; return 1 }`) treated every non-zero exit alike: a 1 stopped the walk by its right name; a 2 — a press that may well have landed — stopped it under the WRONG name ("no control labelled …" for a control vis-ax had found and pressed); a vis-ax crash stopped it under the same wrong name.

**The fix (both helpers, the same rule):** 0 → `pressed '<label>'`; 1 → stop, "no control labelled '<label>' on screen" (unchanged); 2 → logged, `pressed '<label>' — the press call answered an error (vis-ax exit 2); judged by what it did`, and the walk goes on (`wk_press` returns 0); anything else → stop, "vis-ax failed pressing '<label>' (exit <n>)". The README's VX-1166 fact is corrected in place: it now says a press that did not land answers 2 too, and what the two helpers do.

**What judges a press after an exit 2 (TRACED, every `press` in `first-run-walk.sh`):**

| Step | Press | What follows it |
|---|---|---|
| `sign_in` | "Sign in…" | `waitfor "Email" 20 \|\| stop` |
| `sign_in` | "Sign In" | `waitfor "Sign out" 60 \|\| stop` |
| `sign_in` | "Close" (the Account sheet) | nothing directly — a sheet left open is met by the steps after it (the row reads, Settings) |
| `open_protection` | "Protection" | `waitfor "<door>" 15`, one close-and-reopen, then `stop` |
| P5 | "Protection" | the next press, "Record your twelve words…", stops by name (exit 1) if the pane did not open |
| P5 | "Record your twelve words…" | `waitfor "Copy" 20 \|\| stop` |
| P5 | "Copy" | the stash helper refuses unless the clipboard holds twelve words → `stop` |
| P5 | "I've written them down", then "Close" | `waitfor "Close" 5 && press "Close"` — if either did not land, the look stays on screen and every capture is withheld by its markers (the words guard), and P6's `waitfor` stops the walk if the confirm cannot open |
| P6 | "Turn on sync…" | `waitfor "New passphrase" 20 \|\| stop` |
| P6 | "Turn on sync" | P7: `waitfor "$SETUP_LANDED" 180`, else `stop` |
| P7 · J7 | "Done" | `rowreads "Synced" 30 \|\| stop` (the row is read behind the sheet, so a sheet left open is not caught here) |
| J6 | "Sync this library…" | `waitfor "$JOIN_FIELD" 20 \|\| stop` |
| J6 | "Sync this library" | J7: 180 s for the landed line, else `stop` |
| J7 | "OK" (the words notice) | the J7 loop goes on reading for the landed line |
| E1 | "Sign out…" | `waitfor "Sign Out" 15 \|\| stop` |
| E1 | "Sign Out" | `waitfor "Sign in…" 30 \|\| stop` |

Every press that moves the walk forward is followed by a wait for its effect that stops by name; the three that are not (the Account sheet's Close, the look's two doors, Done) are dismissals, and a dismissal that did not land leaves a sheet the later steps meet — never a secret typed into the wrong field (`focus` finds every field by label and stops on a 1; the typing helper re-checks the frontmost build). `castle-walk-lib.zsh` is a library: its walk session judges each act by `wk_waitfor`, captures and state lines, and the log line now says which exit the press had.

**The class, swept (instance × host):** every `vis-ax … press` in `Tools/` — `first-run-walk.sh` `press` (FIXED, pinned); `castle-walk-lib.zsh` `wk_press` (FIXED, pinned); `Tools/VisualWalk/lib.zsh` `vw_ax_press` and `scenarios.zsh:744` — **NOT CHANGED, an option for the orchestrator:** VisualWalk returns the exit to its caller, which turns any non-zero into a harness ERROR ("precondition failed: …") or an abort (`lib.zsh:398`; `scenarios.zsh:323`, `:688`, `:744`, `:771`, `:797`), or ignores it and judges the press by the probe after it (`:343`, `:357`, `:397`, `:552`, `:724`, `:757`); `vw_takes_find_press_chip` (`:950`) reads the exit, verifies by probe and retries — built on the measured refusal. Its run log already tells a 2 apart (the found control's frame line lands in `run.log` before the press; a 1 prints none). VisualWalk separates a harness ERROR from a product FAIL, and making a 2 "go on" there would move a refused press out of ERROR into whatever expectation follows (a FAIL at `:771` and `:797`'s signposts) — a VisualWalk design choice, not this ticket's. `Tools/WalkKit/vx771-lock-drop-walk.zsh` calls vis-ax without `press` (presence only).

**The pin (MEASURED, headless):** `zsh Tools/WalkKit/pins/press-exit-two.zsh` → "press-exit-two: 0 failing of 9". `first-run-walk.sh`'s `press` is cut out of the script by its own text (it lives past the script's guards and cannot be reached by running it); `castle-walk-lib.zsh` is sourced whole under a throwaway `HOME`, repo and evidence folder; vis-ax is a stub that logs its arguments and exits as the case says; the author check, the activation, `osascript`, `cliclick` and `sleep` are functions that only log. Cases per helper: 0 → pressed, goes on; **2 → logged as answered with an error, GOES ON**; 1 → stops by name; 133 (vis-ax crashed) → stops naming the exit; and for the walk, the author check and the activation come before vis-ax and nothing posts an event. **RED ON OLD (MEASURED):** against `git show HEAD:` copies of both files (the pre-fix tree, `9e534552f`) → "press-exit-two: 4 failing of 9" — the 2 and the 133 cases of both helpers, each "STOP no control labelled 'Sign In' on screen" (walk: `status 4`; lib: `RETURNED 1`); the 0 and 1 cases held on both. `zsh -n` clean on both helpers and the pin.

**Not tested live** — no walk ran in this session (the brief forbids it; the QUIET too). **Owed after the lift:** `first-run-walk.sh --self-test`, which covers the script's own guards (its D-5 block compiles `words-guard.swift`, so it needs `swiftc`); this session tried it once with `swiftc` shimmed out and the harness refused the run (a walk script), which is the brief's rule — not retried.
