NOT DONE — unit 8b, the alarm (VX-1363; A-1324-37): the one test file COMPILES unchanged (`b1ebb8051` on `vx-1363-graph-table`: from scratch in the worktree, and incrementally into the fourth pin), and NOTHING has run: no leg G, no check of the walk's bound against a forked-corpse read. The line is not yet trusted. The final comment pass, the result lines and the PR are not done.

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
| 6 | Leg G (window 1) | NOT STARTED — a GO |
| 7 | The line against the outside read in the fourth pin (window 2: legs A1, A2; A3 does not run tonight — the machine lets pages go) | **THE FOURTH PIN IS MINE FROM 05:02:01** (checked idle first: no runner or build on it, porcelain empty) until window 2's legs are read; then given back. **Its build DONE: "** TEST BUILD SUCCEEDED **"**, 05:02:01 → 05:03:55 (114 s, incremental), the file copied into the ignored scratchpad from `b1ebb8051` (`cmp` identical), 0 diagnostics naming it, the line's text in the pin's bundle beside the probes' strings, porcelain still empty. The runner and reader written into the session's scratch folder (`cmp` identical to the kept texts, `zsh -n` clean). **READY for a GO**; legs not run |
| 8 | The final comment pass over the one file; a commit carrying the result lines; READY/DONE | NOT STARTED |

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

## READY — THE PAIR AS IT NOW STANDS (both builds done; one claim, back to back; the machine lets pages go)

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
