NOT DONE — unit 8b, the alarm (VX-1363; A-1324-37): every leg is run and read. The last, G3 on `3fb30ba76`, the branch's final code, was GREEN with the new line (pid and age) printed in place. NOT done: the PR, which waits for the author's merge-order answer; its description is ready below. The 256 MiB step and above was never checked against a corpse read.

# VX-1324 unit 8b — the alarm: VX-1363's end-of-run reading of the graph table, as its own small PR off main

The brief: `notes/plans/vx-1324-test-harness-part-three.md`, "UNIT 8 BRIEF, THE ALARM" (A-1324-37). One new test file in `App/Variorum/VariorumTests/` on the branch `vx-1363-graph-table` (worktree `~/dev/variorum-vx-1363`, cut from main `0112928e0`), one suite, one test, printing ONE line and asserting nothing. This record lives on the run's branch; the file lives on the ticket's branch.

Every claim carries one mark: **MEASURED** (a number or line on record, with where), **TRACED** (read by this session in code or a kept file), **READING** (an inference not shown), **EXTERNAL** (rests on the one read-only Sonnet lookup), **PENDING** (owed to a leg not yet run). Everything unbuilt is **WRITTEN, NOT COMPILED**.

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading, myself: CLAUDE.md and its loaded canon; the resiliency protocol; the plan's binding words (her four points and her 03:31 confirmation), BINDING PRINCIPLES, F-1324-5, F-1324-6, A-1324-25, -36, -37, the review foci, ENVIRONMENT TRAPS, the UNIT 8 brief and THE ALARM brief; unit 8's record whole; the kept probe texts `AAAVX1324U8StartProbeTests.swift.txt`, `ZZZVX1324U8EndProbeTests.swift.txt`, `u8-leg.zsh.txt`; on main `zzzActiveHostCloseTests.swift`, `AAAActiveHostHoldTests.swift`, `LeftWindowsCoverage.swift`, `LeftWindowsCoverageTests.swift` (each whole); the target's other source scans for what they match; the run driver's header; `Tools/assert-tests-ran --help`; the SDK headers for every call and field the file uses; unit 8's kept evidence (`u8-w1`, the fourth pin's `u8w/`) for instrument A's census lines and the corpse listings at the base | DONE |
| 1 | The file: `App/Variorum/VariorumTests/zzzAAGraphTableAlarmTests.swift` | **COMPILED unchanged — `b1ebb8051`, pushed** (row 5); no diagnostic names it. The coverage scan's own blanking, replicated in a throwaway script: braces balance, no `NSWindow(`/`NSPanel(` in code, no string residue (TRACED) |
| 2 | Its name and its place in both orders | DONE — shown below (MEASURED by sorting the target's 885 files plus this one) |
| 3 | The walk's bounding rule | DECIDED (below); a READING until the corpse check (piece 7) |
| 4 | The two WINDOW PLANs | WRITTEN (below); the check runner and the row reader kept as `probes/u8b-leg.zsh.txt` and `probes/u8b-table-rows.py.txt` |
| 5 | The build from scratch in the worktree (`DerivedData/vx1363`) and its log read for warnings in the file | **DONE: "** TEST BUILD SUCCEEDED **"**, 04:54:23 → 05:01:40 (437 s wall; another effort's build ran beside it), at `b1ebb8051`, no change needed to compile. The log: 0 diagnostics naming `zzzAAGraphTableAlarmTests.swift` (112 warnings, all in other files); the file's per-file compile line present; the line's text and `AGGraphVMRegionBaseAddress` found in the built `VariorumTests`; one `.xctestrun`; the worktree clean |
| 6 | Leg G (window 1) | **DONE, GREEN, as predicted** (WINDOW READ) |
| 7 | The line against the outside read in the fourth pin (window 2: legs A1, A2; A3 does not run tonight — the machine lets pages go) | **RUN: A1 all four checks hold; A2 GREEN as a run, checks (ii) and (iv) hold, (i) failed as written (the step corroborated otherwise), (iii) FAILED** (WINDOW READ). The file was taken out of the pin's scratchpad and the pin GIVEN BACK at 05:09:05 (scratchpad listing and porcelain as before; no memory graph written; the products and unit 8's four probes untouched). Before that: **THE FOURTH PIN WAS MINE FROM 05:02:01** (checked idle first: no runner or build on it, porcelain empty) until window 2's legs are read; then given back. **Its build DONE: "** TEST BUILD SUCCEEDED **"**, 05:02:01 → 05:03:55 (114 s, incremental), the file copied into the ignored scratchpad from `b1ebb8051` (`cmp` identical), 0 diagnostics naming it, the line's text in the pin's bundle beside the probes' strings, porcelain still empty. The runner and reader written into the session's scratch folder (`cmp` identical to the kept texts, `zsh -n` clean). **READY for a GO**; legs not run |
| 8 | The in-use ruling built; the rerun; the final comment pass; DONE | **DONE.** Built at `ae0819871`, both incremental builds succeeded. The rerun ran GREEN and all checks hold (RERUN READ, below). The final comment pass `e788fcb28` corrects two sentences to what the rerun measured, changes comments only, no rebuild. The pin was GIVEN BACK at 05:19:47 |

## THE ORCHESTRATOR'S RULINGS ON THIS RECORD (relayed at the lift, 04:53)

1. No rig read runs while my pin build or my pin legs are in flight; I say when the fourth pin is mine and when I give it back.
2. The entry count, the base and the OS version stay in the line; MiB throughout is right.
3. In use counts compressed pages too: accepted, with its reason in the file's doc.
4. The pin's products keeping this suite afterwards is fine: no restoring build.
5. The check runner and the row reader move to `probes/u8b-leg.zsh.txt` and `probes/u8b-table-rows.py.txt`, committed by path with this record — DONE.
6. "About 15–25%" in the comment: accepted.

**The machine's state, RELAYED:** the other effort's whole-Mac gate ran whole in front, no crash ("7,105 tests in 2,890.846 seconds"; a table read ten minutes in, 10.3 MB allocated in a 64 MiB region), and the rig read just before and just after it freed every mount. So the legs' in-use predictions are the let-go figures, and A3 (the kept state) does not run tonight.

## PIECE 1 — THE FILE (WRITTEN, NOT COMPILED; `b1ebb8051`)

- **One suite, one test:** `GraphTableAlarmTests` (the TYPE name for `-only-testing`), display name "The graph table at the end of the run: how near the host came to its ceiling"; one test, `theGraphTableAtTheEndOfTheRun()`, nonisolated and synchronous, whose whole body is `print(GraphTableReading.now().line)` and `fflush(nil)` (the flush puts the line out before the next suite starts, as the probe's HOLD lines did). No expectation, no known-issue mark, no skip, no trait. A whole run's count moves by ONE.
- **The reading** is a `private struct` in the same file: imports `Darwin`, `Foundation`, `Testing` only (the target has member import visibility on; no app module is imported, so it compiles on any tree of the target). It makes no window, writes no default or file, forks nothing, calls nothing private: `dlsym` (public) to find the library's base variable, one load of that variable, `mach_vm_region_recurse` per map entry, one `mach_vm_page_range_query` over the step, `getpagesize`, the OS version from `ProcessInfo`.
- **Concurrency:** the target's settings (TRACED, `project.pbxproj`, the `VariorumTests` Debug block): Swift 6.0, approachable concurrency, NO default actor isolation, member import visibility. The file has no global; its only statics are a `[UInt64]` and an `Int`.

### The line, exactly (WRITTEN; PENDING the build and the legs)

It begins `graph table:` and is one line. Three shapes:

- **A reading:** `graph table: step <S> of 1,024 MiB (that ceiling is an outside reading); <U> MiB in use now, the highest page in use ends at <H> MiB (<N> map entries from 0x<base>; macOS <a.b.c>)` — and `…; <U> MiB in use now, no page in use (…)` when none is.
- **Pages not read:** `graph table: step <S> of 1,024 MiB (that ceiling is an outside reading); its pages not read, kern_return <k> (<N> map entries from 0x<base>; macOS <a.b.c>)`.
- **No reading, by name:** `graph table: not read — this process has no AGGraphVMRegionBaseAddress (macOS …)` · `… — AGGraphVMRegionBaseAddress holds no base (…)` · `… — no map entry begins at the table's base 0x… (…)` · `… — the <n> map entries from the table's base 0x… add up to no step (<w> MiB) (…)`. Every one passes.

`<S>` is the step in MiB; `<U>` the pages in use now × the VM page size, in MiB to one decimal (bytes / 1,048,576 — the same divisor as unit 8's "MB" figures, which were MiB); `<H>` the end of the highest page in use, measured from the base; `<N>` the entries summed to reach the step. In use = present OR paged out (compressed), AND NOT reusable — unit 8's probe counted present only; the compressed pages are added so that a kept page the compressor took late in a long run still counts (no leg has had compression, so on every leg so far the two definitions agree — a READING; the kernel's meaning of the bit is the lookup's, below).

**Examples, with plausible figures (PENDING — not printed by anything yet):**
- Leg G with the page let go (the machine's state since 03:29): `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (4 map entries from 0x12c080000; macOS 27.0.1)`
- The same with the page kept (the state of 02:51–03:19): `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 22.2 MiB in use now, the highest page in use ends at 22.2 MiB (4 map entries from 0x1275f4000; macOS 27.0.1)`
- A whole run late and near the ceiling would read like: `graph table: step 256 of 1,024 MiB (that ceiling is an outside reading); 183.4 MiB in use now, the highest page in use ends at 201.0 MiB (6 map entries from 0x14350c000; macOS 27.0.1)` — a step of 1,024 is the last one, and is said aloud at a gate.

**Two choices the brief did not make, both small and easy to drop (FOR THE ORCHESTRATOR 2):** the line carries the entry count and the base (so any gate's line can be checked against a corpse read, and a mis-bound shows as a wrong count), and the OS version (the measured mechanism is 27.0.1's; a later point release is the moment to re-check, as TEXTKIT2_NOTES does for the editor). The library's own version is NOT printed: reading it means a bundle's Info.plist from disk (a file read) or decoding a Mach-O `current_version` whose relation to "8.0.76" is not known.

## PIECE 2 — THE NAME, AND WHY IT SORTS WHERE IT MUST

**The rule (TRACED, `AAAActiveHostHoldTests.swift`'s header):** a serial hosted run takes its suites in the byte order of their source FILE names, the folder not counting, suites within a file in line order (measured over a whole run in `notes/plans/vx-1260/unit-3-active-host.md`). The close's pin, `theClosesFileSortsAfterEveryOtherSourceFileOfTheTarget`, lists every `.swift` under the target's folder (the scratchpad included) by basename, sorts with String's `<` (byte order for ASCII names) and fails, naming the files, if any sorts after `zzzActiveHostCloseTests.swift`.

**The name: `zzzAAGraphTableAlarmTests.swift`.**
- **Byte order:** every other file of the target begins with an upper-case letter (MEASURED: of the 885 `.swift` files under `VariorumTests/` on main, subfolders included, the only one not beginning upper-case is the close), and every upper-case byte (0x41–0x5A) is below `z` (0x7A) — so `zzz…` sorts after all of them, the `ZZ…`/`ZZZ…` probes of a scratchpad included. Against the close: `zzzA` = `zzzA`, then `A` (0x41) against `c` (0x63) — mine first.
- **Without case:** lower-cased, every other name begins `a`–`w` (below `z`); against the close, `zzzaa` against `zzzac`: `a` before `c` — mine first.
- **Shown, not argued (MEASURED, 2026-12-14, on main's tree plus this name):** Python's byte order, `str.lower()` and `str.casefold()`, and `sort` under `LC_ALL=C`, `LC_ALL=C sort -f` and `LC_ALL=en_US.UTF-8`, each put it 885th of 886, after `WriteWordCountFlipTests.swift` and right before `zzzActiveHostCloseTests.swift`.
- **The name unit 8 floated, `zzzAGTableTests.swift`, is the wrong name:** byte order puts it before the close (`G` 0x47 < `c` 0x63), but without case `zzzag` sorts after `zzzac` — exactly the brief's warning.
- **The open branches** (fetched 2026-12-14; `git diff --name-only origin/main...<branch>` for every remote branch with test-target changes: `vx-1170-takes-compare-follow-ups`, `vx-1232-comment-pass`, `vx-1232-lanes-tags-polish-2`, `vx-1323-tag-delete`, `vx-1324-test-harness-part-three`): none adds a test file whose name begins lower-case or `zz`, or names a graph table. The fence (A-1324-4) binds edits of existing files; this is a new file, which no branch has.
- **In the fourth pin** (where window 2 compiles it into the scratchpad beside unit 8's `AAA…`, `ZZ…` and `ZZZ…` probes): byte order runs `ZZZVX1324U8EndProbeTests.swift` (0x5A…) before `zzzAA…` — so in legs A1–A3 the end probe's HOLD comes before this file's line, in the same host, with nothing mounting between. (Without case the probes would sort after the close; they are throwaway and never on main.)

## PIECE 3 — THE WALK'S BOUNDING RULE

### What the readings on record show (MEASURED: instrument A's census lines in the kept console logs of every leg, `~/dev/variorum/App/Variorum/DerivedData/vx1324-evidence/u8-w1/` and the fourth pin's `DerivedData/vx1324-u8/u8w/`; and the two corpse listings at the base)

| Reading | The old walk printed (entries · region · tags) | What it was |
|---|---|---|
| L0k `c.peak`, L0c8 every census from `control.after`, L0b `d.start` and others | 4 · **64.0** · [0] | the 64 MiB table alone, a gap after it |
| L0 and L0m `f.peak` onward, L0k/L0km `f.peak` onward | 6 · **256.0** · [0] | the 256 MiB table alone; the corpse summary of the same host counts 128.0M in the table's zone (5 regions) and one "Untagged (reserved)" region of 128.0M — so the last entry is most likely a reserved tail (READING) |
| L0r `end`; L0 `c.peak`–`f.start`; L0k/L0km `d.peak`–`f.start`; L0c and L0ca most mount censuses | 64 · 64.9–65.0 · [0, 51] or [0, 1, 51] | the 64 MiB table, then about 0.9 MB of touching neighbours, CoreAnimation's tag 51 among them, until the old walk's 64-entry cap |
| L0 `a.baseline` | 3 · 4.3 · [0] | the 4 MiB table (1 + 3 MiB), then a 0.3 MB **untagged** neighbour touching it |
| L0r `start` | 3 · 11.5 · [0] | the 4 MiB table, then a 7.5 MB **untagged** neighbour touching it |
| L0m, L0k, L0km, L0c8 baselines | 6–7 · 39.1–39.6 · [0] | the 4 MiB table, then about 35 MB of **untagged** neighbours over 4–5 touching entries |
| L0c `cand.baseline` | 37 · **392.6** · nine tags | the 4 MiB table and 388 MB of touching neighbours — "the walk that ran past a 4 MiB table" |
| L0b `a.baseline`, L0ca/L0c8a baselines | 10–49 · 4.2–40.5 · [0, 42, 51, …] | the 4 MiB table and neighbours of several tags |

**The corpse listings at the base** (MEASURED, `hold-end-vmmap-at-base.txt` of L0r and `hold-rig-vmmap-at-base.txt` of L0): at the 64 MiB step (L0r) the entry at the base is `1275f4000-1276f4000` (1 MiB) and the next `1276f4000-1279f4000` (3 MiB); at the 256 MiB step (L0) `14350c000-14360c000` (1 MiB) and `14360c000-14390c000` (3 MiB). Both are "shared memory", `r--/r-x`, `SM=SHM`, named `AttributeGraph_0x…` — the table's zone. Before the base sit unrelated mappings (an untagged 12 MiB `rw-` region; `__LINKEDIT`). Instrument A's `agStart` was +0 in every census of every leg: the table's first entry begins exactly at the variable's value.

So: **the table is a run of entries, not one mapping** (1, 3, then larger ones), all tag 0, summing to exactly a step; its internal boundaries fall on the smaller steps (1 and 4 MiB at least — MEASURED for those two; that every growth leaves a boundary at the old step is the outside reading); and **untagged mappings can touch its end** (four legs show it). A tag bound alone does not stop a walk at a 4 MiB table; a step bound alone, taken as "the first step reached", would stop at 1 MiB.

### The rule (as written in `walk()`)

1. The first entry must BEGIN EXACTLY at the base (the entry holding the base, or the first above it, is asked for; if its start is not the base, nothing is counted and the line says "no map entry begins at the table's base").
2. Walk forward while each entry begins exactly where the last one ended (no gap) and carries the FIRST entry's user tag; stop at the first gap, the first other tag, 64 entries, or 1,024 MiB walked.
3. Keep the running sum; each time it equals a step exactly (1, 4, 16, 64, 256, 1,024 MiB), that is the table's step so far. **The table's step is the LAST step the sum lands on** — not the first (which would be 1 MiB) and not the walk's total (which counts neighbours).
4. The page query covers exactly `[base, base + step)` — no neighbour page is ever counted, and the highest page in use can never lie past the step.
5. If the sum lands on no step, the line says so by name with the entries and bytes walked; the test still passes.

**Against every reading above (READING, from the totals; the entries' individual sizes were not printed except the first two):** the 64 MiB tables land at 1, 4, 16 (READING), 64 → **64** whether a gap, a tag-51 neighbour or 0.9 MB of untagged neighbours follows (those cannot add the 192 MiB needed to land on 256); the 256 MiB tables → **256**; the 4 MiB tables → **4**, unless the untagged neighbours that touch them sum, with the table, to exactly 16 or 64 MiB at an entry's end.

**The one way it can over-read, said plainly:** a touching run of mappings with the table's tag that adds exactly three times the table's size (12 MiB after a 4 MiB table, 192 MiB after 64, 768 MiB after 256). After a 64 or 256 MiB table — the only steps a whole run's end shows — that needs 192 MiB or more of touching untagged memory, which no reading has come near (under 1 MB). After a fresh host's 4 MiB table it needs 12 MiB, and the 35 MB of untagged neighbours in four baselines could in principle supply it: window 2's leg A1 reads exactly that case against the corpse. **The ways it can under-read** are all said by name in the line (an entry with another tag inside the table; a base that is not an entry's start). **Considered and not used:** bounding by protection (`r--`) or share mode (`SM=SHM`) — on record for the first two entries only; window 2 records them for every entry of the table, which is the evidence a tighter rule would need. The entry's object offset (each table entry's offset equalling its distance from the base, if each growth keeps the old contents in place) — an outside reading, not shown.

### How window 2 checks it against a forked-corpse read (the comparison, written before it runs)

At the end probe's HOLD (unit 8's `ZZZVX1324U8EndProbe`, which prints instrument A's census at `end` and `end.afterHold` and holds the host while the runner reads it), the check runner `u8b-leg.zsh` (`probes/u8b-leg.zsh.txt`) takes unit 8's three reads — `vmmap -forkCorpse -summary`, `vmmap -forkCorpse <pid> <base>`, `heap --forkCorpse` — and ONE more: **`vmmap -forkCorpse -interleaved -noCoalesce <pid>`**, the whole map in address order with every map entry its own row (both options read in `man vmmap`; `-forkCorpse` as unit 8 used it). `u8b-table-rows.py` (`probes/u8b-table-rows.py.txt`) then prints the rows from the base: each row's offset from the base, its size, its type, protection, share mode and detail, while the rows touch; and where the run of touching rows that vmmap names after the table's zone (`AttributeGraph_0x…`) ends. Then this file's line prints in the same host, seconds later, with nothing mounting between. **The line is trusted for that host only if all four hold:**

| | Check | Predicted |
|---|---|---|
| (i) STEP | The run of touching rows from the base named after the table's zone ends exactly at base + the line's step — or, when the table has grown past what its zone covers, a touching `(reserved)` row right after that run ends there — and the row after that end, if it touches, is of another type or detail | equal |
| (ii) ENTRIES | The line's entry count equals the number of corpse rows from the base to base + step | equal (2 at the 4 MiB step, 4 at 64, 6 at 256) |
| (iii) IN USE | The line's MiB in use against the summary's zone row (`AttributeGraph_0x…`, its bytes allocated): at least that, at most 1.3 × it + 0.5 MiB (a page counts whole; unit 8's three pairs were +16%, +21%, +24%); and against the end probe's `end.afterHold` census (`agInUseMB`, the old walk): at most it, and equal when that walk's `agRegionMB` is the step (it counted no neighbour) | inside both |
| (iv) BASE | The line's base = the HOLD line's base = the first corpse row's start | equal |

A failed check is a finding: the line is not trusted, the session stops and returns with the corpse rows, and nothing lands until a rule is checked.

## PIECE 4 — THE LINES I AM LEAST SURE WILL COMPILE (WRITTEN, NOT COMPILED)

Most of the file is the probe's own shapes, which compiled and ran in ten legs: `dlsym(UnsafeMutableRawPointer(bitPattern: -2), …)`, `assumingMemoryBound(to: UInt.self).pointee`, the `mach_vm_region_recurse` call with its rebound `integer_t` pointer and `&count` inside the closure, `mach_vm_page_range_query` with the buffer's address as `mach_vm_address_t`, `mach_task_self_`, `getpagesize()`, `fflush(nil)`. What is new, least sure first:

1. `let held = Int32(VM_PAGE_QUERY_PAGE_PRESENT) | Int32(VM_PAGE_QUERY_PAGE_PAGED_OUT)` and `Int32(VM_PAGE_QUERY_PAGE_REUSABLE)` — the probe used literals (0x1, 0x800); these are the header's plain integer macros (`mach/vm_statistics.h`, outside any guard, TRACED), which Swift imports as `Int32` constants; the `Int32(…)` makes the line hold if they arrive as `Int`. The fix if not: the literals 0x1, 0x10, 0x800.
2. `return (UInt64(start), UInt64(size), info.user_tag)` into a labelled tuple return type `(start:, size:, tag:)` — an unlabelled tuple converting to a labelled one.
3. `static let steps: [UInt64] = [1, 4, 16, 64, 256, 1024].map { UInt64($0) << 20 }` — inference of a literal through `map`.
4. `for index in 0..<min(Int(filled), pages) where dispositions[index] & held != 0 && dispositions[index] & givenBack == 0` — precedence (`&` binds tighter than `!=` in Swift).
5. `if let unread = unread { … }` inside a computed property of a `private struct`, and the struct's implicit `init()` called from its own static.

## WINDOW READ — G, A1, A2 (claim `vx-1324`, 05:05:4x → 05:07:50, the stage coordinator's GO of 05:05, untimed, beside builds)

**At the claim (05:05:42):** zero Variorum instances by both strict forms, no Problem Reporter, no booted simulator, the QUIET flag absent, load 25.63 32.27 21.41 (another build of this run in a different worktree); the newest crash report the polish round's 02:34:49 one, and a marker file touched for counting new ones. **At the release (05:07:50):** zero instances by both forms, no Problem Reporter, **0 new crash reports** since the marker, no booted simulator, load 29.53 31.66 22.65.

### The result lines (MEASURED, each from the driver's `result.txt` and `meta.txt`)

| Leg | The run's own line | Executed / expected | Failing | Restarts · new crash reports · instances after | Evidence (ignored) |
|---|---|---|---|---|---|
| G | "✔ Test run with 13 tests in 4 suites passed after 7.130 seconds." | 13 of 13, skipped 0 (`assert-tests-ran` GREEN); 4 suites named, 4 started | none | 0 · 0 · 0 | `~/dev/variorum-vx-1363/App/Variorum/DerivedData/vx1363-evidence/G/` (tree `b1ebb8051`, clean) |
| A1 | "✔ Test run with 2 tests in 2 suites passed after 18.994 seconds." | 2 of 2, skipped 0 (GREEN); 2 named, 2 started | none | 0 · 0 · 0 | the fourth pin's `DerivedData/vx1324-u8/u8w/A1/` (tree `1f212f43e`, clean) |
| A2 | "✔ Test run with 5 tests in 3 suites passed after 26.308 seconds." | 5 of 5, skipped 0 (GREEN); 3 named, 3 started | none | 0 · 0 · 0 | `…/u8w/A2/` |

### The alarm's line, exactly as each leg printed it

- **G:** `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (4 map entries from 0x13932c000; macOS 27.0.1)`
- **A1:** `graph table: step 4 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (2 map entries from 0x122a34000; macOS 27.0.1)`
- **A2:** `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 12.6 MiB in use now, the highest page in use ends at 15.5 MiB (4 map entries from 0x139354000; macOS 27.0.1)`

### Leg G (MEASURED, its console log)

The order, as predicted:
1. `BookOutlineCostTests`' three tests (3.992 s).
2. The coverage suite. Its own line: **"left-windows coverage: 886 files, 323 make a window, 390 helpers, opt-outs none"** — one file more than main, the same 323 window files as session 5a's L1. Its 7 tests passed.
3. The alarm's suite. Its line printed between its test's start and pass lines, after the coverage suite's end.
4. The close: `aRunAskedToBeActiveWasActiveFromTheHoldToHere()` passed (0.001 s, nothing asked) and **`theClosesFileSortsAfterEveryOtherSourceFileOfTheTarget()` passed** (0.007 s) with this file in the target.

The line reads the let-go state's figures, as predicted: step 64, 4 entries, 1.1 MiB in use.

### Leg A1 — the small table: all four checks HOLD

The corpse at the end probe's HOLD (05:06:50; summary 1.6 s, at the base 0.2 s, the whole map 0.9 s, heap 15.6 s):
- The zone row: `AttributeGraph_0x7cf70bc2a0  4096K  1136K  1136K  0K  23049  997K  139K  13%  2`.
- The old-mapping row: `AttributeGraph Data (old mapping)  1024K … 1`.

The rows from the base (`hold-end-table-rows.txt`):
```
touches  +0.00 .. +1.00 MiB    1.00 MiB  shared memory   r--/r-x  SM=SHM  AttributeGraph_0x7cf70bc2a0
touches  +1.00 .. +4.00 MiB    3.00 MiB  Malloc          rw-/rwx  SM=COW  AttributeGraph_0x7cf70bc2a0
touches  +4.00 .. +11.52 MiB   7.52 MiB  mapped file     r--/rw-  SM=COW  (a system font)
touches  +11.52 .. +17.95 MiB  6.44 MiB  mapped file     r--/rw-  SM=COW  (a system appearance bundle)
touches  +17.95 .. +36.86 MiB 18.91 MiB  mapped file     r--/rw-  SM=COW  (a GPU driver bundle)
touches  +36.86 .. +39.09 MiB  2.23 MiB  mapped file     r--/rw-  SM=COW  (a system font)
touches  +39.09 .. +39.25 MiB  0.16 MiB  Malloc Metadata rw-/rwx  SM=COW  (a malloc zone's structure)
GAP      +39.27 .. +39.28 MiB
```
The end probe's old walk at the hold: `agEntries=7 agRegionMB=39.2 agTags=[0, 1] agInUseMB=3.7`; after it `agInUseMB=3.5`.

The checks:
- **(i) STEP holds.** The zone-named rows end at +4.00 MiB, which is base + step 4. The next touching row is of another type (a mapped file).
- **(ii) ENTRIES holds.** 2 = 2 rows.
- **(iii) IN USE holds.** 1.1 MiB lies between 0.97 MiB allocated and the bound 1.77 MiB. It is below the old walk's 3.5, which counted the touching mapped files' pages.
- **(iv) BASE holds.** `0x122a34000` is the line's base, the HOLD line's base, and the first row's start.

**This is the case the bound exists for.** About 35 MiB of touching tag-0 mappings followed the table — mapped system files, which carry no user tag. The old walk ran over them to 39.2 MiB; the line stopped at 4.

**Measured too: a protection or share-mode bound would have been wrong.** The table's 3 MiB entry here is `rw-/rwx SM=COW`, typed "Malloc" by vmmap. On A2's host it is `r--/r-x SM=SHM`.

### Leg A2 — the stepped table: (ii) and (iv) hold, (i) FAILED AS WRITTEN, (iii) FAILED

The corpse at the HOLD (05:07:37; summary 3.1 s, at the base 1.0 s, the whole map 3.6 s, heap 13.9 s):
- The zone row: `AttributeGraph_0x790d0bc2a0  4096K  2976K  32K  0K  23049  997K  0K  0%  2`.
- The old-mapping row: `AttributeGraph Data (old mapping)  3072K  2048K  2048K  0K … 3`. The whole map's own row for it reads `3072K 0K 0K 2048K` — **2 MiB of the old mappings SWAPPED/compressed** on this host (load near 30).
- `heap` shows no `NSHostingView<BookView>` and no `BookViewModel` instance (the mount was let go).

The rows from the base:
```
touches  +0.00 .. +1.00 MiB    1.00 MiB  shared memory   r--/r-x  SM=SHM  [1024K 0K 0K 0K]      AttributeGraph_0x790d0bc2a0
touches  +1.00 .. +4.00 MiB    3.00 MiB  shared memory   r--/r-x  SM=SHM  [3072K 2976K 32K 0K]  AttributeGraph_0x790d0bc2a0
touches  +4.00 .. +16.00 MiB  12.00 MiB  shared memory   r--/r-x  SM=SHM  [12.0M 11.5M 0K 0K]   (no detail)
touches  +16.00 .. +64.00 MiB 48.00 MiB  Untagged        rw-/rwx  SM=COW  [48.0M 0K 0K 0K]      (no detail)
GAP      +506.72 .. +506.78 MiB
```

The end probe's old walk (present-only):
- At the hold: `agEntries=4 agRegionMB=64.0 agTags=[0] agInUseMB=1.1 agHighestInUseMB=1.1 agPresentMB=19.5 agReusableMB=18.4`.
- After the hold: `agInUseMB=1.1 agHighestInUseMB=1.1 agPresentMB=1.1 agReusableMB=0.0`.

The checks:
- **(i) FAILED AS WRITTEN; the step is CORROBORATED otherwise.**
  - vmmap names only the first two rows (4 MiB) after the zone, and the row after them is "shared memory", not a reserved row.
  - My prediction was wrong, not the line. In the let-go state vmmap's zone row covers only the first 4 MiB of a 64 MiB table. L0c's corpse row already read `4096K … 2` at the 64 MiB step, and I misread it when writing the check.
  - **Three things on the corpse side corroborate step 64:**
    - The table's rows are exactly 1, 3, 12 and 48 MiB — the growth tails 3·4ⁿ — touching and summing to exactly 64 MiB, then a gap of over 440 MiB.
    - **The old-mapping row counts 3 regions: three growths from 1 MiB, so 64 MiB.** A1's 1 region means 4 MiB, and L0r's 3 and L0's 4 match their own steps too. This is a corpse-side reading of the step independent of the walk (a READING that one old mapping is left per growth, consistent with all five hosts on record).
    - The old walk itself read 4 entries, 64.0 MiB, tags [0], with a gap after.
- **(ii) ENTRIES holds.** 4 = the 4 rows from the base to +64.
- **(iii) IN USE FAILED.** The line read 12.6 MiB, above the zone's 0.97 MiB allocated and its bound of 1.77, and above the old walk's present-only 1.1 MiB read seconds before in the same host with nothing mounting between. The line's highest page in use (15.5 MiB) falls inside the 12 MiB row at +4..+16 MiB, whose corpse resident at the hold was 11.5M. **The only difference between the two counts is the PAGED_OUT bit I added**, so at least 11.5 MiB of that row read as paged out at the line's moment (MEASURED as a difference; that it is that bit is the one change between the two definitions). That it is not live data is MEASURED by the zone's 997K allocated and the let-go `heap`.
  - The mechanism is NOT shown. A READING that fits: the 18.4 MiB of reusable pages left the resident set during the hold; on a shared-memory row (SM=SHM, mapped twice), a reusable page may be compressed rather than discarded under pressure, and then reports PAGED_OUT without REUSABLE. The swapped old mappings (2 MiB) show that the compressor was taking table memory on this host.
  - **The lookup's "REUSABLE never with PAGED_OUT" holds at an instant but does not protect the count across a page's life.**
- **(iv) BASE holds.** `0x139354000` everywhere.

### What this changes — THE PROPOSAL (nothing changed in the file; the cold review has not run)

1. **In use goes back to the probe's measured definition: PRESENT and not REUSABLE.**
   - In every leg of unit 8 and in A1/A2, that count agreed with the zone's bytes allocated within +16–24% (A2's old walk: 1.1 against 997K).
   - In the file: `let held = Int32(VM_PAGE_QUERY_PAGE_PRESENT)`.
   - The doc's sentence becomes: "present and not given back as reusable; a page the compressor holds is not counted — so under memory pressure the figure can read low, and the step is the alarm that does not."
   - My earlier change (FOR THE ORCHESTRATOR 3, accepted) is withdrawn on this evidence: it over-read eleven-fold on the first host under pressure.
   - **Option, yours:** also print the compressed pages separately ("… 1.1 MiB in use now, 11.5 MiB more held by the compressor, live or not …"). That keeps the fact without calling it in use. I recommend the plain revert: the alarm's job is the step, and a figure whose meaning is unknown invites a wrong reading at a gate.
2. **The file's other claims stand as measured.** These are the step, the entry count, the base, the bound by tag and step (A1 is its live case), the name and its order (G, the close's pin), and the zero failures.
3. **The corpse check for any re-run is corrected to what A1/A2 showed.** (i) becomes: the touching rows from the base sum to exactly the line's step, then a gap or a row of another type; and the old-mapping row's region count n gives the step 4ⁿ MiB. vmmap's zone naming is NOT the table's extent in the let-go state.
4. **What it costs:**
   - One edit of two lines in the file (the mask and the doc sentence), committed by path.
   - One incremental build in the worktree; then G again, plus A2 again in the pin (its pin build is 114 s) to show (iii) with the present-only count against the corpse.
   - About 5 minutes on the stage.
   - The cold review then reads the corrected file. The review comes after the change, so no second review round is needed for it.

## G3 READ (claim `vx-1324`, 05:56:05 → 05:56:32, the stage coordinator's GO of 05:55, untimed; the QUIET flag on for a build hold, not binding this leg; no build started)

- **At the claim:** zero Variorum instances by both strict forms, no Problem Reporter, no simulator, load 5.47.
- **At the release:** zero instances, no Problem Reporter, 0 new crash reports, load 4.55.
- **The result line:** "✔ Test run with 13 tests in 4 suites passed after 6.323 seconds." — executed 13 of 13, skipped 0, `assert-tests-ran` GREEN; 4 suites named, 4 started; no failing test; 0 restarts; 0 new crash reports; 0 instances after. Tree `3fb30ba76`, clean; evidence `~/dev/variorum-vx-1363/App/Variorum/DerivedData/vx1363-evidence/G3/` (ignored).
- **The coverage line:** "left-windows coverage: 886 files, 323 make a window, 390 helpers, opt-outs none".
- **The close's two tests:** `aRunAskedToBeActiveWasActiveFromTheHoldToHere()` passed (0.001 s); `theClosesFileSortsAfterEveryOtherSourceFileOfTheTarget()` passed (0.006 s).
- **The alarm's line**, printed after the coverage suite and before the close (the process id written `<pid>` here — the repo is public): `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (4 map entries from 0x13b0b4000; pid <pid>, host up 10 s; macOS 27.0.1)`.
- **The printed pid is the host's:** the same run's console carries one system log line from that very process id.

## THE PR DESCRIPTION (final; ready to paste; process ids written `<pid>`)

A whole Mac run's count of tests moves by one. This adds one test file, `zzzAAGraphTableAlarmTests.swift`, with one suite and one test that prints a single line and asserts nothing. It is an alarm, not the fix: it cannot fail a run, and it frees nothing. What keeps book pages alive late in a long run is still open on the ticket.

**What the line reads.** It reads how full SwiftUI's graph table is in the test host at the end of a hosted run. AttributeGraph keeps every SwiftUI graph of a process in one table, which grows fourfold (1, 4, 16, 64, 256 MiB) and never shrinks. Two whole Mac runs stopped about 42 minutes in with "precondition failure: exhausted data space" when it was full.

The test:
- finds the table from the library's exported base variable (`AGGraphVMRegionBaseAddress`, a data symbol on macOS 27.0.1, read and never called);
- walks the map entries that touch from that base and carry the first entry's tag, and takes the table's step as the last fourfold size their running sum lands on exactly;
- queries the pages of that range.

It prints the step, the MiB in use now, where the highest page in use ends, the entry count, the base, the host's process id and how long it has been up, and the macOS version. The 1,024 MiB ceiling is named as an outside reading.

**What "in use" means.** "In use" means pages present and not given back to the system as reusable; pages the compressor holds are not counted in it. When there are any, they are printed apart, as "N MiB more held by the compressor, live or let go", because they may be pages the table has already let go. The first commit's message describes an earlier definition, which also counted compressed pages as in use. On a host under memory pressure that definition read 12.6 MiB where the table held about 1 MiB, so it was changed.

**After a crash.** When the test runner restarts a crashed host, the last suites run in a fresh host, and the line then reads only that last host. Its process id and age are what show this.

**Its place in the order.** The file's name sorts its suite after every other file of the target and before the active-host close, in byte order and without case. Nothing pins that place.

**Why it can be trusted.** The line was checked against a forked copy of the test host, read from outside with `vmmap`, in targeted runs on this machine.

- **The stepped table:** a 300-note book page mounted and let go. "✔ Test run with 5 tests in 3 suites passed after 10.968 seconds." The line read `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (4 map entries from 0x13ba58000; macOS 27.0.1)`.
  - The step: the copy's map rows from the table's base were 1, 3, 12 and 48 MiB, touching and summing to exactly 64 MiB, then a gap. The three old mappings the table's growths left behind give the same step.
  - The entries: four, as printed.
  - In use: equal to an independent in-process count over the same range (1.1 MiB, highest page 1.1 MiB), and within a page-rounding margin of the 997K the table's zone held.
  - The base: the address printed is where the copy's table began.
- **The small table:** a fresh host. "✔ Test run with 2 tests in 2 suites passed after 6.611 seconds." The line read `graph table: step 4 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (2 map entries from 0x126338000; macOS 27.0.1)`.
  - The step: the copy's rows were 1 and 3 MiB, landing on exactly 4 MiB, with 35 MiB of untagged mapped system files touching the table's end. A walk without the bound ran on to 39 MiB. The one old mapping gives the same step.
  - The entries: two.
  - In use: 1.1 MiB against the zone's 997K.
  - The base: matched.
- **A targeted run of four suites:** a page-mounting suite, the window-coverage scan, this test and the active-host close. "✔ Test run with 13 tests in 4 suites passed after 6.377 seconds." The line printed after the scan and before the close, and the close's own check that its file sorts last stayed green.
- **The same run after the final changes:** "✔ Test run with 13 tests in 4 suites passed after 6.323 seconds." The line read `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (4 map entries from 0x13b0b4000; pid <pid>, host up 10 s; macOS 27.0.1)`. The process id it printed was the host's own.

The 256 MiB step and above was never checked against a corpse read, because nothing was kept that night.

Part of VX-1363

## THE REVIEW'S FINDINGS APPLIED (`3fb30ba76` on `vx-1363-graph-table`; the table is the plan's "VX-1363'S LADDER")

**Built:** one incremental build in the worktree, the QUIET flag checked absent first: "** TEST BUILD SUCCEEDED **", 05:32:50 → 05:34:03 (73 s). No diagnostic names the file; its per-file compile line is present; the new text ("host up") is in the bundle. No pin build and no pin leg (the orchestrator's word).

What changed, finding by finding (one commit, one file, +32/−11):
- **1:** the reading's tail gains `pid <n>, host up <s> s`. The process's own start time comes from `sysctl(CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid())` → `kp_proc.p_un.__p_starttime`: read-only, no fork, no file. If unread, the tail says "host up for an unread time". The header says that after a restart the line reads only that last host, and that the pid and the age show it. The sentence about the step being "the largest the run ever needed" now speaks of one host's life. The "not read" shapes are unchanged (they print no table).
- **3:** the 1 MiB / 20 MiB figures are said to be a one-suite host's; a whole run's let-go level is higher and is what its own first lines show.
- **4:** `walk()`'s doc says a touching same-tag mapping is counted only if the running sum lands exactly on a later step at its end.
- **6:** "no run here has seen that step" is gone; the reason the ceiling is an outside reading stays.
- **7:** "sorts after every other file of the target today …; nothing pins that place".
- **8:** `symbol.load(as: UInt.self)` in place of `assumingMemoryBound(to: UInt.self).pointee`.
- Findings 2 and 5 are record and PR-description changes, no code.

**Why the corpse checks still stand, line by line:**
- **The base read:** `load(as: UInt.self)` and the former `assumingMemoryBound(to: UInt.self).pointee` both read the same eight aligned bytes at the same address. Only the defined form changed: the same value is read.
- **`walk()` and `mapEntry(at:)`:** not touched (its doc only).
- **`queryPages()`:** not touched.
- **`line`:** one added interpolation in the tail; the head, the in-use clause and the compressor clause are as checked.
- **`now()`:** one added line before the symbol lookup, assigning a string from `getpid()` and a sysctl read of this process's own start time. It touches nothing the reading reads.
- **`hostAge()`:** new and separate from the table.

So G2, B2 and B1's readings are this code's readings but for the tail's new text. G3 shows the new line printed and the order unchanged.

### READY — G3, one short leg (the worktree's products at `3fb30ba76`)

`BookOutlineCostTests LeftWindowsCoverageTests GraphTableAlarmTests ActiveHostCloseTests` (4 types), expect 13, evidence `DerivedData/vx1363-evidence/G3`, through the run branch's driver, targeted, no claim.

**Predicted:**
- "✔ Test run with 13 tests in 4 suites passed …", executed 13, skipped 0.
- The coverage line with 886 files.
- The close's `theClosesFileSortsAfterEveryOtherSourceFileOfTheTarget()` green.
- The line after the coverage suite and before the close: `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (4 map entries from 0x…; pid <the host's pid>, host up <about 8–20> s; macOS 27.0.1)`. The pid is the one the console's host launch shows.

About 0.5 minutes of leg; **asking 2.** Not timed; nothing forced.

## RERUN READ — G2, B2, B1 on `ae0819871` (claim `vx-1324`, 05:18:26 → 05:19:37, the stage coordinator's GO of 05:18, untimed)

**At the claim:** zero Variorum instances by both strict forms, no Problem Reporter, no booted simulator, the QUIET flag absent, load 14.32. A start marker was touched for counting crash reports. **At the release (05:19:37, right after B1's reads):** zero instances by both forms, no Problem Reporter, **0 new crash reports**, no simulator, load 5.94.

| Leg | The run's own line | Executed / expected | Failing | Restarts · new crash reports · instances after | Tree |
|---|---|---|---|---|---|
| G2 | "✔ Test run with 13 tests in 4 suites passed after 6.377 seconds." | 13 of 13, skipped 0, GREEN; 4 named, 4 started | none | 0 · 0 · 0 | `ae0819871`, clean |
| B2 | "✔ Test run with 5 tests in 3 suites passed after 10.968 seconds." | 5 of 5, skipped 0, GREEN; 3 named, 3 started | none | 0 · 0 · 0 | pin `1f212f43e`, clean (the file at `ae0819871` in its scratchpad) |
| B1 | "✔ Test run with 2 tests in 2 suites passed after 6.611 seconds." | 2 of 2, skipped 0, GREEN; 2 named, 2 started | none | 0 · 0 · 0 | the same |

**The alarm's line, exactly as printed:**
- **G2:** `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (4 map entries from 0x13a9fc000; macOS 27.0.1)`
- **B2:** `graph table: step 64 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (4 map entries from 0x13ba58000; macOS 27.0.1)`
- **B1:** `graph table: step 4 of 1,024 MiB (that ceiling is an outside reading); 1.1 MiB in use now, the highest page in use ends at 1.1 MiB (2 map entries from 0x126338000; macOS 27.0.1)`

No compressor clause printed in any leg: no table page was paged out in these three hosts.

**G2:** the order as before; the coverage line "left-windows coverage: 886 files, 323 make a window, 390 helpers, opt-outs none"; the close's `aRunAskedToBeActiveWasActiveFromTheHoldToHere()` passed (0.001 s) and `theClosesFileSortsAfterEveryOtherSourceFileOfTheTarget()` passed (0.005 s).

**B2 — the stepped table: all checks HOLD.** The corpse at the HOLD (05:19:12; summary 1.3 s, at the base 0.2 s, the whole map 0.9 s, heap 4.5 s):
- The zone row: `AttributeGraph_0x78d14e8380  4096K  2976K  32K  0K  23049  997K  0K  0%  2`.
- The old-mapping row: `3072K … 3` regions, none swapped this time.
- `heap` shows no `NSHostingView<BookView>`.

The rows from the base:
```
touches  +0.00 .. +1.00 MiB    1.00 MiB  shared memory  r--/r-x  SM=SHM  [1024K 0K 0K 0K]      AttributeGraph_0x78d14e8380
touches  +1.00 .. +4.00 MiB    3.00 MiB  shared memory  r--/r-x  SM=SHM  [3072K 2976K 32K 0K]  AttributeGraph_0x78d14e8380
touches  +4.00 .. +16.00 MiB  12.00 MiB  shared memory  r--/r-x  SM=SHM  [12.0M 12.0M 0K 0K]
touches  +16.00 .. +64.00 MiB 48.00 MiB  Untagged       rw-/rwx  SM=COW  [48.0M 5280K 0K 0K]
GAP      +195.67 .. +195.70 MiB
```
The end probe's old walk: at the hold `agEntries=4 agRegionMB=64.0 agTags=[0] agInUseMB=1.1 agHighestInUseMB=1.1 agPresentMB=21.2 agReusableMB=20.0`; after the hold, the same.

The checks:
- **(i) holds.** The touching rows sum to exactly 64 MiB (1 + 3 + 12 + 48), then a gap. The old-mapping row counts 3 regions, and 4³ MiB = 64.
- **(ii) holds.** 4 entries = 4 rows.
- **(iii) holds.** 1.1 MiB in use lies between 0.97 MiB allocated and 1.77. **In use and the highest page EQUAL the old walk's 1.1 and 1.1** (same definition, same 64.0 MiB range). No compressor figure was printed; the bound for one was 21.2 − 1.1 = 20.1 MiB.
- **(iv) holds.** `0x13ba58000` in the line, the HOLD line and the first row.

**B1 — the small table: all checks HOLD.** The corpse at the HOLD (05:19:31; summary 0.9 s, at the base 0.2 s, the whole map 0.9 s, heap 4.0 s):
- The zone row: `AttributeGraph_0x783b4e8380  4096K  1136K  1136K  0K  23049  997K  139K  13%  2`.
- The old-mapping row: `1024K … 1` region.

The rows from the base:
```
touches  +0.00 .. +1.00 MiB    1.00 MiB  shared memory  r--/r-x  SM=SHM  AttributeGraph_0x783b4e8380
touches  +1.00 .. +4.00 MiB    3.00 MiB  Malloc         rw-/rwx  SM=COW  AttributeGraph_0x783b4e8380
touches  +4.00 .. +11.52 MiB   7.52 MiB  mapped file    r--/rw-  SM=COW  (a system font)
touches  +11.52 .. +17.95 MiB  6.44 MiB  mapped file    r--/rw-  SM=COW  (a system appearance bundle)
touches  +17.95 .. +36.86 MiB 18.91 MiB  mapped file    r--/rw-  SM=COW  (a GPU driver bundle)
touches  +36.86 .. +39.09 MiB  2.23 MiB  mapped file    r--/rw-  SM=COW  (a system font)
GAP      +98.38 .. +212.38 MiB (the test bundle's text)
```
The end probe's old walk at the hold and after: `agEntries=6 agRegionMB=39.1 agTags=[0] agInUseMB=4.1 agHighestInUseMB=39.0`.

The checks:
- **(i) holds.** The touching rows land on exactly 4 MiB at a row boundary, and the next row is another type (a mapped file). The old-mapping row counts 1 region, and 4¹ MiB = 4.
- **(ii) holds.** 2 entries = 2 rows.
- **(iii) holds.** 1.1 MiB lies between 0.97 and 1.77, and is below the old walk's 4.1, which ran over the touching mapped files to 39.1 MiB — not equal, as predicted.
- **(iv) holds.** `0x126338000` everywhere.

**After the release:** the file was taken out of the fourth pin's scratchpad. The listing (unit 8's four probes) and the porcelain (empty) are as before, no memory graph was written, and the products and probes were left untouched. **The pin was given back at 05:19:47.**

**The final comment pass, `e788fcb28` on `vx-1363-graph-table` (comments only, 0 code lines changed, so no rebuild):**
- The 64 MiB table's four entries are now named as measured (1, 3, 12 and 48 MiB).
- "About 15–25% above the zone's bytes allocated" becomes "about 10–25%" (the let-go hosts measured about +13%; the kept-page probe readings +16 to +24%).

`git diff --stat origin/main...HEAD`: one file, `App/Variorum/VariorumTests/zzzAAGraphTableAlarmTests.swift`, 190 lines added.

## THE RULING AND THE RERUN (ruled after the window read; built 05:10–05:15)

**Ruled by the orchestrator** (its ruling 3 withdrawn on A2's evidence; my reading of check (i) accepted):
1. "In use now" is present and not reusable again, with the doc sentence: a page the compressor holds is not counted, so under memory pressure the figure can read low; the step is the reading that cannot.
2. Pages the compressor holds are printed as their own figure, ONLY when there are any — counted as paged out and not present within the same step. With none, the line keeps its old shape. The doc says in one sentence why the two are not added (A2's host: 11.5 MiB the table had given back read as paged out).
3. The step, the entry count, the base, the bound and the name stand. The highest page in use follows the in-use definition.
4. The rerun's checks: (i) as rewritten; (iii) adds that in use EQUALS the end probe's old-walk figure, and that the compressor figure, when printed, is at most `agPresentMB − agInUseMB` at the hold.

**Built — `ae0819871` on `vx-1363-graph-table`, pushed.** The commit message states what changed and why, with A2's figures.
- `queryPages()`: a present page counts as in use unless it is reusable, and only such pages move the highest page. A page not present but paged out counts in `pagesCompressed`. The kernel never reports both bits on one page (PIECE 5).
- The line appends `; <C> MiB more held by the compressor, live or let go` only when `pagesCompressed > 0`.
- The doc paragraph says the above in five sentences.
- **Placement, said:** the compressor clause follows the whole in-use clause ("… MiB in use now, the highest page in use ends at … MiB"), so that clause stays one piece, and comes before the parenthesised entries and base.

The builds:
- **The worktree, incremental:** "** TEST BUILD SUCCEEDED **", 05:12:07 → 05:13:08 (61 s). The QUIET flag was checked absent first. 0 diagnostics name the file, and the new clause's text is in the built bundle.
- **The fourth pin is MINE AGAIN FROM 05:13:23.** I checked first that no runner or build was on it and that its porcelain was empty. The file at `ae0819871` was copied into its ignored scratchpad (`cmp` identical). Its incremental build: "** TEST BUILD SUCCEEDED **", 05:13:23 → 05:14:35 (72 s), 0 diagnostics naming the file, the clause's text beside the probes' strings in the bundle. Its porcelain is still empty.

**The runner:** the first window's evidence folders `u8w/A1` and `u8w/A2` are kept, so the rerun uses new leg names. `probes/u8b-leg.zsh.txt` now accepts `B1`/`B2` as A1/A2 again (sha256 `8a1a1aec7192…`, `zsh -n` clean; the scratch copy `cmp` identical). Leg G's rerun uses a fresh evidence folder, `G2`.

### The line's shapes, exactly as the code prints them (COMPILED; PENDING the rerun)

- No page held by the compressor: `graph table: step <S> of 1,024 MiB (that ceiling is an outside reading); <U> MiB in use now, the highest page in use ends at <H> MiB (<N> map entries from 0x<base>; macOS <a.b.c>)`
- Some held by the compressor: `graph table: step <S> of 1,024 MiB (that ceiling is an outside reading); <U> MiB in use now, the highest page in use ends at <H> MiB; <C> MiB more held by the compressor, live or let go (<N> map entries from 0x<base>; macOS <a.b.c>)`
- With no page in use, `the highest page in use ends at <H> MiB` reads `no page in use`. The "not read" shapes are unchanged.

### READY — the rerun (one claim; G2 in the worktree, then B2 and B1 in the pin)

| Leg | Suite types (count) | Expect | Predicted, before it runs | Minutes |
|---|---|---|---|---|
| **G2** | `BookOutlineCostTests LeftWindowsCoverageTests GraphTableAlarmTests ActiveHostCloseTests` (4), products `DerivedData/vx1363` at `ae0819871`, evidence `DerivedData/vx1363-evidence/G2` | 13 | "✔ Test run with 13 tests in 4 suites passed …". The coverage line "886 files, 323 make a window". The close's sort pin green. The line: step 64, 4 entries, about 1.0–1.5 MiB in use. The compressor clause most likely absent (present only if this host compresses table pages) | ~0.5 |
| **B2** (A2 again) | `BookOutlineCostTests ZZZVX1324U8EndProbe GraphTableAlarmTests` (3), the pin | 5 | "✔ Test run with 5 tests in 3 suites passed …". Step 64, 4 entries. **In use and the highest page EQUAL the end probe's `end.afterHold` `agInUseMB` and `agHighestInUseMB`** (same definition, same range when its `agRegionMB` is 64.0). A compressor clause, if printed, is at most the hold's `agPresentMB − agInUseMB`. (i): the touching corpse rows from the base sum to exactly 64 MiB (1, 3, 12, 48), then a gap or another type, and the old-mapping row counts 3 regions (4³ MiB). (ii) 4 = 4 rows. (iii) in use between the zone's bytes allocated and 1.3 × it + 0.5 MiB, and equal to the old walk. (iv) the base the same everywhere | ~0.7 |
| **B1** (A1 again; under a minute — A1's runner took 30 s) | `ZZZVX1324U8EndProbe GraphTableAlarmTests` (2), the pin | 2 | "✔ Test run with 2 tests in 2 suites passed …". Step 4, 2 entries. In use at most the old walk's `agInUseMB` (equal only if that walk stopped at 4.0 MiB; A1's ran over touching mapped files). The old-mapping row counts 1 region. Checks (i), (ii) and (iv) as A1 | ~0.5 |

**Asked: 6 minutes** (about 2 of legs, the rest the holds' reads and the release). Not timed; no quiet machine needed. Nothing forced or reverted.

**After:** the release; the result lines in the traps' form; the checks per leg with the corpse rows. Then the file comes out of the pin's scratchpad, and the pin is given back with its products and unit 8's four probes untouched.

## (SUPERSEDED BY THE RERUN ABOVE) READY — THE PAIR AS IT NOW STANDS (both builds done; one claim, back to back; the machine lets pages go)

| Leg | Where (products) | Suite types (count) | Expect | Predicted, before it runs | Minutes |
|---|---|---|---|---|---|
| **G** | `~/dev/variorum-vx-1363`, `DerivedData/vx1363` at `b1ebb8051` | `BookOutlineCostTests LeftWindowsCoverageTests GraphTableAlarmTests ActiveHostCloseTests` (4) | 13 | "✔ Test run with 13 tests in 4 suites passed …", executed 13, skipped 0; the coverage line "left-windows coverage: 886 files, …, opt-outs none"; the close's sort pin green; **the line after the coverage suite and before the close: step 64, 4 map entries, about 1.0–1.5 MiB in use (the page let go), the highest page in use up to about 22 MiB** | ~2 |
| **A1** | the fourth pin, `DerivedData/vx1324-u8` (rebuilt 05:03:55) | `ZZZVX1324U8EndProbe GraphTableAlarmTests` (2) | 2 | "✔ Test run with 2 tests in 2 suites passed …"; one HOLD (`end`) answered with four corpse reads; **step 4, 2 map entries, at most 4.0 MiB in use and the highest page at most 4.0 MiB**; checks (i)–(iv) hold; the end probe's old walk reads 4.2 MiB or more (its neighbours) | ~1.5 |
| **A2** | the same | `BookOutlineCostTests ZZZVX1324U8EndProbe GraphTableAlarmTests` (3) | 5 | "✔ Test run with 5 tests in 3 suites passed …"; **step 64, 4 map entries, about 1.0–1.5 MiB in use against about 1 MB allocated in the zone row (`64.0M` virtual, 4 regions)**, `heap` showing no `NSHostingView<BookView>`; checks (i)–(iv) hold | ~2 |

**Asked for the pair: 12 minutes** (about 6 of legs; the rest the holds' reads, the evidence and the release). Not timed; no quiet machine needed. No knob in G; `TEST_RUNNER_VX1324_U8=1` only in A1/A2. Nothing forced or reverted. A3 does not run tonight. **After:** the release, the result lines in the traps' form, the comparison (i)–(iv) per leg, the file out of the pin's scratchpad and the pin given back.

## WINDOW PLAN 1 — the branch compiles on main, and leg G

**(1) The tree and the products.** The worktree `~/dev/variorum-vx-1363` at `b1ebb8051` (main `0112928e0` plus the one file), clean. Products `App/Variorum/DerivedData/vx1363` (gitignored), built FROM SCRATCH, off the stage, after the QUIET flag is checked in `~/dev/variorum-vx-1324/App/Variorum/DerivedData/vx1324-QUIET` immediately before: from `App/Variorum`, in its own session and polled (`perl -MPOSIX -e 'exit 0 if fork; POSIX::setsid(); exec @ARGV' zsh -c 'xcodebuild build-for-testing -scheme Variorum -destination "platform=macOS" -configuration Debug -derivedDataPath DerivedData/vx1363 > DerivedData/vx1363-build.log 2>&1'`, then `grep -q '\*\* TEST BUILD \(SUCCEEDED\|FAILED\) \*\*'` in calls under three minutes); the log read for any `error:` or `warning:` naming `zzzAAGraphTableAlarmTests.swift`. A compile error is fixed in the file, committed with what it was, pushed, and rebuilt (incremental). About 3 GB of disk; the time from scratch is not measured here (a guess of 10–25 minutes, packages resolved from the local cache).

**(2) The leg.** From `App/Variorum`, `X=( DerivedData/vx1363/Build/Products/*.xctestrun(N) )` (exactly one), and:
```
only=(-only-testing:VariorumTests/BookOutlineCostTests -only-testing:VariorumTests/LeftWindowsCoverageTests
      -only-testing:VariorumTests/GraphTableAlarmTests -only-testing:VariorumTests/ActiveHostCloseTests)   # 4 suite types
perl -MPOSIX -e 'exit 0 if fork; POSIX::setsid(); exec @ARGV' ~/dev/variorum-vx-1324/Tools/hosted-run --targeted \
  --evidence DerivedData/vx1363-evidence/G --expect-at-least 13 --note "VX-1363 the alarm, leg G" \
  -- xcodebuild test-without-building -xctestrun $X[1] -destination 'platform=macOS' $only
```
(the driver is on the run's branch, not on main; it reads the tree's SHA from the current directory; no `--claim` — the session releases). Polled on `DerivedData/vx1363-evidence/G/result.txt`. No knob. Not in front.
- **Expected totals:** 3 + 7 + 1 + 2 = **13 tests in 4 suites**, executed 13, skipped 0; `assert-tests-ran` GREEN; the console shows the four suites started, in the order BookOutlineCostTests, LeftWindowsCoverageTests, GraphTableAlarmTests, ActiveHostCloseTests.
- **Predicted:** "✔ Test run with 13 tests in 4 suites passed after …" · the coverage line `left-windows coverage: 886 files, <as on main> make a window, …, opt-outs none` (one file more than main, no window file more) · `theClosesFileSortsAfterEveryOtherSourceFileOfTheTarget` passed with this file present · **the alarm's line printed after the coverage suite's end and before the close's start**, reading **step 64** (one 300-note mount takes the table from 4 to 64 MiB, as in every unit 8 leg), **4 map entries**, and **either** about 1.0–1.5 MiB in use (the page let go — today's state, normal host, not key) with the highest page in use anywhere up to about 22 MiB, **or** about 21–23 MiB in use with the highest page near it (the page kept — the 02:51–03:19 state); which of the two it is says which state the machine is in, and is written down as such, not as a verdict.

**(3) Forced or reverted:** none. An instrument has no red-on-old (the brief); the corpse check of window 2 stands in for it. The four "not read" branches are not exercised by any leg (the variable cannot be removed from a host, and the file takes no knob by the brief) — said, not shown.

**(4) Minutes:** the build is off the stage. The leg: about 2 minutes (xcodebuild's start, the 300-note mount's few seconds, the source scan of 886 files, the rest instant). **Asking 5.**

**(5) A quiet machine:** not wanted — nothing is timed; the leg can run beside builds.

**After the leg:** `Tools/stage release --who vx-1324` (the session's own release, as the traps say), then the result line in the traps' form (the run's own line quoted, executed against expected, every failing test, restarts, zero instances by path, new crash reports since the leg began, Problem Reporter). The products stay for the review's reruns until the orchestrator says delete.

## WINDOW PLAN 2 — the line against the outside read, in the fourth pin

**(1) The tree and the products.** `~/dev/variorum-vx-1324-pin4`, detached at `1f212f43e`, `git status --porcelain` empty (MEASURED now: 0 lines), its ignored scratchpad holding unit 8's four probes (`AAAVX1324U8StartProbeTests.swift`, `ZZVX1324U8CandidatesProbeTests.swift`, `ZZVX1324U8OutlineRigProbeTests.swift`, `ZZZVX1324U8EndProbeTests.swift`) — left exactly as they are. Steps, off the stage: (a) the QUIET flag absent; (b) **no rig read on the pin's products in flight** (the orchestrator's pre-gate read uses them; my build rewrites the test bundle); (c) `git -C ~/dev/variorum-vx-1363 show b1ebb8051:App/Variorum/VariorumTests/zzzAAGraphTableAlarmTests.swift > <pin4>/App/Variorum/VariorumTests/scratchpad/zzzAAGraphTableAlarmTests.swift` (or the final commit's, if leg G led to a fix), `cmp` against the commit's blob; the porcelain still empty (the scratchpad is ignored); (d) one incremental build from the pin's `App/Variorum`: `xcodebuild build-for-testing -scheme Variorum -destination 'platform=macOS' -configuration Debug -derivedDataPath DerivedData/vx1324-u8 > DerivedData/vx1324-u8/alarm-build.log 2>&1`, in its own session, polled; "** TEST BUILD SUCCEEDED **" read, and the line's text found in the built `VariorumTests` (`strings … | grep -c 'graph table: step'`); (e) the two kept texts `probes/u8b-leg.zsh.txt` and `probes/u8b-table-rows.py.txt` written byte for byte into the session's scratch folder as `u8b-leg.zsh` and `u8b-table-rows.py`, `zsh -n` on the first and `python3 -I -m py_compile` on a copy of the second.

**(2) The legs** — each `perl -MPOSIX -e 'exit 0 if fork; POSIX::setsid(); exec @ARGV' zsh <scratch>/u8b-leg.zsh ~/dev/variorum-vx-1324-pin4 <LEG>`, polled on `<pin4>/App/Variorum/DerivedData/vx1324-u8/u8w/<LEG>.done` in calls under three minutes; knob `TEST_RUNNER_VX1324_U8=1` only (no sampler); through the pin's own `Tools/hosted-run --targeted`, no claim; evidence under `u8w/<LEG>/`.

| Leg | Suite types (count) | `--expect-at-least` | Predicted, before it runs |
|---|---|---|---|
| **A1 — a small table** | `ZZZVX1324U8EndProbe GraphTableAlarmTests` (2) | 2 | "✔ Test run with 2 tests in 2 suites passed …". A fresh host's table at the **4 MiB** step (every leg's first census: MEASURED). The end probe's old walk at `end`: `agRegionMB` 4.2 to about 40 — over its neighbours. The corpse: the zone row about `4096K` virtual over 2 regions, bytes allocated about 1–3 MB (the orchestrator's first outside read: 4096K, 1779K allocated — RELAYED in unit 8's record); the rows from the base: 1 MiB and 3 MiB named after the zone, then a row that does not touch or is of another type or detail. **The line: `step 4 … (2 map entries from 0x<the HOLD's base>…)`, in use at most 4.0 MiB, the highest page in use at most 4.0 MiB**, checks (i)–(iv) holding. This is the case where the old walk ran past the table, and where an untagged neighbour run could land on 16 — the rows printed show whether one touches |
| **A2 — a table that has stepped** | `BookOutlineCostTests ZZZVX1324U8EndProbe GraphTableAlarmTests` (3) | 5 | "✔ Test run with 5 tests in 3 suites passed …". The table at the **64 MiB** step after the 300-note mount. The corpse: the zone row `64.0M` virtual over 4 regions; the rows from the base: four named after the zone (1, 3, then two summing 60 MiB). **The line: `step 64 … (4 map entries …)`**; in use about 1.0–1.5 MiB against about 1 MB allocated if the page was let go (`heap` at the hold then shows no `NSHostingView<BookView>`), or about 21–23 MiB against about 18.3 MB if kept (one `NSHostingView<BookView>`); checks (i)–(iv) holding |
| A3 — only if pages are being kept that hour (the orchestrator's rig read says so) | `ZZVX1324U8OutlineRigProbe ZZZVX1324U8EndProbe GraphTableAlarmTests` (3) | 12 | Two holds (`rig`, `end`), each read. Four kept mounts take the table to **256 MiB**: the line `step 256 … (6 map entries …)`, about 81.6 MiB in use against about 70.1 MB allocated; the corpse rows: five named after the zone summing 128 MiB, then the touching `(reserved)` row ending at +256 MiB — the case check (i)'s second clause is for. If pages are let go, the table stays at 64 and the leg says nothing A2 does not: not run |

**(3) Forced or reverted:** nothing in the product or the probes; the only "red" is a failed check (i)–(iv), which stops the window and returns.

**(4) Minutes:** the build off the stage — unit 8's incremental probe builds in this pin took 149, 148 and 343 s (MEASURED there), so about 3–6 minutes. On the stage: A1 about 1.5 minutes (a host's launch, the hold's four reads — unit 8 measured summary 1.5–2.8 s, at base 0.5–2.0 s, heap 7.5–23 s; the whole map not measured, guessed 2–6 s), A2 about 2 minutes, A3 about 3. **Asking 8 for A1 and A2; 12 with A3.** Windows 1 and 2 may share one claim, back to back, if the builds are both done.

**(5) A quiet machine:** not wanted — nothing is timed; the corpse reads leave the live host running.

**After the legs:** the session releases (`Tools/stage release --who vx-1324`); the file is removed from the pin's scratchpad and the scratchpad listed (unit 8's four probes, as before) and the porcelain read (empty, as before); the evidence stays in `u8w/A1`, `u8w/A2` (ignored); the comparison table (i)–(iv) per leg goes into this record with the rows quoted short. **The pin's products then still carry this file's suite** (it runs only when a leg names it, and no rig or candidates leg does); one more incremental build without it is the orchestrator's call (FOR THE ORCHESTRATOR 4).

### The check runner — kept text `probes/u8b-leg.zsh.txt` (sha256 `1265d0dc56cc…`, `zsh -n` clean)

Derived from unit 8's `u8-leg.zsh.txt`: its refusals, its HOLD answer and its rules unchanged (it never claims or releases the stage, never posts an event, never captures the display, never signals a process); its legs replaced by A1, A2 and A3; ONE read added at each HOLD, `vmmap -forkCorpse -interleaved -noCoalesce <pid>`, then the row reader over it. Written into the session's scratch folder byte for byte at the window, beside the row reader.

### The row reader — kept text `probes/u8b-table-rows.py.txt` (sha256 `c77eda0724a2…`, `py_compile` clean)

Run as `python3 -I u8b-table-rows.py <hold-…-vmmap-map.txt> <0xbase>`: the rows from the base while they touch, each with its offset, size, type, protection, share mode and detail, then where the run of touching rows vmmap names after the table's zone ends (and a touching reserved row after it). Tried on unit 8's two kept at-base listings (TRACED, read-only): it parses both, the `--->` row included, and reports 2 touching rows named after the zone ending at +4.00 MiB — all an at-base listing holds; the whole map is what window 2 reads.

## PIECE 5 — THE LOOKUP (EXTERNAL; one read-only Sonnet subagent)

Asked what `mach_vm_page_range_query` reports for a compressed page, whether PRESENT and PAGED_OUT can coincide, what a page released with `MADV_FREE_REUSABLE` reports, and whether the call caps the range. Answered from XNU's open source (`main` of apple-oss-distributions/xnu; older tags not checked), the lookup's sureness in brackets:
- **A compressed page reports `PAGED_OUT` (high).** `mach_vm_page_range_query` (`osfmk/vm/vm_user.c`) → `vm_map_page_range_info_internal` (`osfmk/vm/vm_map.c`): a resident page sets `PRESENT` and stops; otherwise, for an internal object, `vm_object_compressor_pager_state_get(…) == VM_EXTERNAL_STATE_EXISTS` sets `PAGED_OUT`, down the shadow chain. Memory-entry-backed memory (the table's mapping is "shared memory") is internal and takes the same road. So the file's "present or held by the compressor" is the kernel's own split.
- **`PRESENT` and `PAGED_OUT` never coincide (high)** — the second is reached only when the page lookup found nothing.
- **`REUSABLE` is reported only on a resident page, as `PRESENT|REUSABLE`, and never with `PAGED_OUT` (high):** marking a page reusable drops its compressed copy (`vm_object_deactivate_page` → `vm_object_compressor_pager_state_clr`). So "(present or paged out) and not reusable" counts every page the table still holds, resident or compressed, and no page it gave back.
- **No refusal by size (high):** the public call walks the range in 1 GiB chunks (`MAX_PAGE_RANGE_QUERY`) and stops only when the caller's buffer is full; holes and entries with no object read as 0, and the range need not lie in one map entry. The file asks for at most 1 GiB with a buffer of exactly the step's pages. The map lock is taken per entry, so the result is not an atomic snapshot — at the end of a run nothing grows the table.
- The rarely set footprint road (`task_self_region_footprint()`) keeps the same split; not ours.

## FOR THE ORCHESTRATOR

1. **The order of what follows:** at the lift and your word, the build from scratch in the worktree (no stage); then window 1 (leg G) and window 2 (A1, A2) — which may share one claim back to back — each on your GO with its exact claim line. Window 2's pin build must not overlap a rig read on the pin's products (your pre-gate read uses them; A-1324-31's "unit 8 keeps the fourth pin to itself" was written for exactly this).
2. **Two small choices in the line, yours to keep or drop:** the entry count and the base (for any gate's line to be checkable against a corpse read; a mis-bound shows as a wrong count) and the OS version. Dropping either is a one-line edit. The unit is MiB throughout (the brief said MB; unit 8's "MB" figures were MiB by their divisor, so the numbers compare directly).
3. **In use counts compressed pages too** (present or paged out, not reusable) — a change from the probe's present-only, so a kept page the compressor took late in a long run still counts. No leg has had compression; the lookup (PIECE 5) confirms from XNU's source that a compressed page reports `PAGED_OUT`, never with `PRESENT` or `REUSABLE`, so the two counts agree on every leg so far and part only when the compressor has taken table pages. If you would rather the line match the probe's definition exactly, it is one mask.
4. **The pin's products after window 2** carry this file's suite until the next build there (it runs only when a leg names it; no rig or candidates leg does). One more incremental build without it restores them exactly; your call.
5. **Where the window-2 texts live — RULED (moved):** `probes/u8b-leg.zsh.txt` and `probes/u8b-table-rows.py.txt`, committed by path with this record.
6. **The brief's "10–20%"** (the line's pages above the corpse's bytes allocated) recomputed from unit 8's three pairs is +16% (L0: 81.6 against 70.1), +21% (L0r: 22.2 against 18.3) and +24% (L0c: 1.2 against 997K); the file's comment says "about 15–25%".
7. **Leg G runs the driver from the run's branch** (`~/dev/variorum-vx-1324/Tools/hosted-run`; main has no `Tools/hosted-run` yet). It records the current directory's tree, so its meta names `vx-1363-graph-table`'s SHA.

## WHAT I DID NOT VERIFY

- That the file compiles (no compiler has seen it); that its line prints where the order says; that its bound agrees with a corpse read on any host — all PENDING on the two windows.
- The four "not read" branches: no leg can reach them (the brief allows no knob).
- What the table's 3rd and later entries are (size, protection, share mode): only their totals are on record; window 2's whole-map read records them.
- That a 4 MiB table's touching untagged neighbours never sum, with it, to exactly 16 or 64 MiB (A1 shows one host).
- The compressed-page semantics of the page query on THIS kernel: PIECE 5 reads XNU's current open source (EXTERNAL, high), not macOS 27.0.1's build of it, and no leg has had a page compressed. And every claim the file's comment takes from the outside reading (the 1,024 MiB ceiling, fourfold growth from 1 MiB, the table never shrinking, old contents kept at the front).
- The time a from-scratch `build-for-testing` takes in a fresh derived-data folder on this machine today.
