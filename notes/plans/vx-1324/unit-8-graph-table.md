NOT DONE — unit 8 (F-1324-5; ticket VX-1363) is a read-first session: nothing is built, nothing has run, nothing was on the stage. The measuring probe below is DESIGNED, not written as code; its window has not run; every claim about AttributeGraph's table that rests on the outside lookup is marked EXTERNAL — it comes from reimplementations of an older AttributeGraph (6.5.1) and is not shown against this machine's 8.0.76.

# VX-1324 unit 8 — the whole-Mac test host reaches SwiftUI's graph-table ceiling (F-1324-5, VX-1363)

The brief: `notes/plans/vx-1324-test-harness-part-three.md`, UNIT 8 BRIEF, and finding F-1324-5; narrowed mid-session by the orchestrator's relay of the crashed effort's memory leg and the stage coordinator's note (2026-12-14 ~01:20): the question became **what a page-mounting suite leaves in the host, and what fills AttributeGraph's table**, and piece 4 (a measuring probe and its window plan) became the main deliverable.

Every claim carries one mark: **MEASURED** (a number or line on record, with where it is kept), **TRACED** (read by this session from code or a kept file), **READING** (an inference not shown), **EXTERNAL** (rests on the one read-only Sonnet lookup; its sureness said), **RELAYED** (the other effort's or the coordinator's words, not re-read by me beyond what is said).

## LIVE STATUS

| # | Piece | State |
|---|---|---|
| 0 | Required reading: the plan whole, the resiliency protocol, VX-1261's FOR A LATER READER / A-1261-12 / F-1261-1, -2, -5, -6, -7 / rows 2, 2w, 8, unit 2's leftovers record whole, the profile's pile-up legs, the kept probes (the census probe, the U2 probe's instruments), the teardown's files and its pins, VX-229's suite, the crash report (frames), the polish round's kept memory files | DONE — TEXTKIT2_NOTES §3's pool line not re-read (VX-1261's F-1261-6 carries its measured form); the coverage scan read for its header only |
| 1 | What fills the table | DONE, short (below) — the lead narrowed by the relay |
| 2 | How to count it cheaply in a host | DONE, short; the table's base is a DATA symbol on this OS (MEASURED), so the probe reads it and never calls it |
| 3 | What could let SwiftUI's own windows go | DONE, short |
| 4 | The measuring probe and its WINDOW PLAN | DONE as design (below); the probe's code is not written; READY needs the orchestrator's word to write it and build it in a pinned checkout (A-1324-25) |
| 5 | The lookup's facts folded in | DONE (PIECE 5) |

## WHAT IS MEASURED ABOUT THE CRASH

- **The precondition is the table's own space, not memory.** The unified log, the host's pid, 00:56:32.924: `[com.apple.attributegraph:error] precondition failure: exhausted data space` — the only AttributeGraph line in that host's 42-minute life (read with `log show`, process filter, 00:14:10–00:56:40). The crash report's application-specific information says only `abort() called`. MEASURED.
- **The frames** (`~/Library/Logs/DiagnosticReports/Variorum-2026-12-14-005836.ips`, read with a script for its fields; AttributeGraph 8.0.76, SwiftUI 8.0.84.1.406 on macOS 27.0.1): main thread, `AG::precondition_failure` ← `AG::data::table::grow_region()` ← `alloc_page(zone&, unsigned)` ← `zone::alloc_slow` ← `zone::realloc_bytes` ← `vector<AG::OutputEdge>::reserve_slow` ← `Graph::add_output_edge` ← `add_input` ← `AGGraphGetValue` ← `DynamicLayoutViewChildGeometry.updateValue` … ← `GraphHost.flushTransactions` ← `NSHostingView.beginTransaction` ← SwiftUI's run-loop observer ← `+[XCTWaiter _synchronouslyWaitForTimeInterval:]`. So the request that tripped it was one node's output-edge list growing during an ordinary layout update of whatever hosting view was on screen. MEASURED (the frames); that the grower is a bystander is a READING the next line supports.
- **Where in the run:** host launched 00:14:15, captured 00:56:33 (42 min). The kept bundle (`~/dev/variorum/App/Variorum/DerivedData/vx-1232-evidence/GATE-run1-hostcrash.xcresult`, read with `xcresulttool … summary`): 7,105 tests; the crash charged to `TourOfferCardTests.theCardSitsInTheBandAboveTheWordsCardAndItsLeavingMovesNothing(withWordsCard:road:)` ("Crash: Variorum at +[XCTWaiter _synchronouslyWaitForTimeInterval:]. libsystem_c.dylib: abort() called"); the restarted host's line "✘ Test run with 999 tests in 169 suites failed after 364.586 seconds with 1 issue." — so about 6,100 tests ran in the host that died. The run was in front (`Tools/active-host`). MEASURED. The tour suite is green alone three times (RELAYED).
- **What the memory legs show (RELAYED numbers, re-read by me from their kept files `mem-main.rss/.log`, `mem-b4g.rss/.log` in the same folder, joined by my own script):** on main's 25-suite slice the host's RSS rises from about 325 MB to **935 MB inside `BookOutlineCostTests` and is back at 332 MB three seconds after that suite ends**; the slice ends at about 296 MB. On the gate tree's 35-suite slice: about 370 MB → **1,212 MB inside the same suite → 376–520 MB after**, ending at 520 MB. So the "keepers" named in the relay are, by these samples, **peaks inside a suite, not memory kept after it**; what a slice keeps is about 0–150 MB over 25–35 suites. MEASURED (their samples, my join). RSS is not AttributeGraph's table and cannot see it (next section).
- **From VX-1261's record (MEASURED there):** a whole run's footprint 0.9 GB two minutes in → 2.46 GB at the end (row 2w); peaks 3.5 GB in front and 2.9 GB normal (its gate). Its teardown empties every test-made window's content (147 of 147 after the Takes slice, footprint 1,637 → 441 MB). The runner's pool held VX-229's 12 dismissed SwiftUI sheet windows and 5 popover windows with their content after that suite's 6 tests (H1); no SwiftUI sheet or popover window survived the 35-suite Takes slice. Nothing on record has ever read AttributeGraph's table.

## PIECE 1 — what fills the table (short)

**The four suites the relay names mount exactly the way the sweep reaches (TRACED):** `BookOutlineCostTests` (`BookOutlineCostTests.swift:129–142`), `BindDoorTests` (`BindDoorTests.swift:95–111`), `MintArrivalScrollTests` (`LanePlusLandingTests.swift`'s `LaneRig.mount`, `:167–191`, which even empties its own window) and `BookViewTests` (`BookViewTests.swift:190–208` and its siblings): a plain `NSWindow` made in the test, `contentView = NSHostingView(rootView: …)`, no `contentViewController`, ordered out and closed in a `defer`. Class exactly `NSWindow`, born after the test's snapshot: `.leftWindowsLetGo` empties every one of them at the test's end. Nothing in those files keeps the window, the hosting view or a model in a static or across tests. So for these suites the sweep's net holds by construction, and the RSS curve agrees (the 935 MB comes back).

**What the sweep does not reach in them (TRACED):**
- `BindDoorTests` presents SwiftUI's bind SHEET; its `defer` ends it. The sheet's window is SwiftUI's class, so it is never emptied, and VX-229's chain (MEASURED in VX-1261 H1: a dismissed sheet window's hosting view holds the content and its model, and the window sits in the runner's pool) says it keeps its hosting view and graph for the rest of the run. One per presentation that lived through an await.
- DEBUG static hooks in app code keep the last mounted model alive: `BindDoorProbe.openShelfDoor` (`BookOrderAndConversion.swift:651`, set by `ShelfView.swift:319`) captures the `ShelfViewModel`, and through it its session and in-memory store. **Bounded:** each mount overwrites it, so one model per hook, not one per test. How many such hooks exist was not counted.
- The host's own scene window (the dev-store app's Bookcase, live through the whole run — `TourOfferCardTests.swift:316–320` says so) exists before every test, so no sweep touches it; whether its graph grows during a run is not known. App code makes windows only through SwiftUI scenes (`openWindow` in `RootView.swift`, `EditorCommands.swift`, the Takes bar, the commit bar, quick note; no `NSWindow(`/`NSPanel(` and no window subclass in `Variorum/` or `Shared/`), so any test that reaches one of those doors leaves a `SwiftUI.AppKitWindow` the sweep never empties. Whether any test does is not counted; the probe's end census shows the class counts.

**The table, as the lookup describes it (EXTERNAL, PIECE 5; not shown on 8.0.76):** one per process, shared by every graph; 512-byte pages in one anonymous region that starts at 1 MiB and grows ×4 (1, 4, 16, 64, 256 MiB, 1 GiB); the next growth from 1 GiB overflows a 32-bit size and is exactly "exhausted data space". **So the ceiling is 1 GiB of AttributeGraph data in one host** — not the machine's memory. Freed pages are reused, and whole free 32 KiB chunks are given back to the OS (`madvise`), so **RSS falls while the region stays at its largest size; the region never shrinks**. That is why the relay's RSS coming back says nothing about the table. A request larger than a page needs a CONTIGUOUS run of free pages, and when none exists the table grows even if enough scattered pages are free. A growing edge list (the crash's own frames) is reallocated to a power-of-two buffer, and the old buffer stays in its subgraph's free list until that subgraph is cleared.

**Three readings of what fills the table — none shown:**
- **R1, accumulation:** live graphs the sweep never reaches (SwiftUI's sheet and popover windows, the app's scene windows, anything else holding a hosting view) raise the in-use floor suite by suite, until one big page mount's peak — the 300-note outline is the largest the relay found — needs more than 1 GiB.
- **R2, fragmentation at the last step:** the peak of the biggest mount took the region to its last size; afterwards, a request for a contiguous run (a grown edge list) finds none in a scattered table and asks to grow past 1 GiB, with modest live data.
- **R3, long-lived graphs growing inside themselves:** a graph that lives the whole run — the host's own Bookcase window, every retained sheet — keeps the dead buffers of its own reallocated edge lists until it is torn down, which it never is.
- **What tells them apart:** the table's region size and its in-use pages, read at test boundaries across a slice and across repeats of one big mount, beside deinit counts of the mount's own hosting view and models. R1: the in-use floor climbs suite after suite while each mount's objects are freed. R2: the in-use floor comes back after every mount and the region sits at 1 GiB well before the crash. R3: the floor climbs even across tests that mount nothing new and free what they mount. Common to all three: the objects themselves are freed, as the relay's RSS suggests.
- **Outside reports (EXTERNAL, third-party, not Apple):** another project's test host on macOS 27.2 aborted in `grow_region` after about 960 test cases in one process and passed in fresh short runs; another found closed windows' hosting-view graphs freed only when an autorelease pool drained, and fixed its abort with a pool per picture — the same holder VX-1261 measured here (F-1261-6).

## PIECE 2 — how to count it (short)

| Instrument | What it reads | Cost | Proven on this toolchain? |
|---|---|---|---|
| `task_info(TASK_VM_INFO).phys_footprint` | the host's footprint | microseconds | YES (VX-1261's census probe) — not the table |
| `NSApp.windows` census by class, content kept or nil, visible | who holds hosting views through windows | about a millisecond per thousand windows; main thread | YES (VX-1261's census probe, `probes/ZZVX1261U2bCensusProbeTests.swift.txt`) |
| deinit counters on a probe-made `NSHostingView` subclass and models (weak refs) | whether one mount's objects are freed | free | YES (VX-1261's U2 probe) |
| **AttributeGraph's region (instrument A):** the VARIABLE `AGGraphVMRegionBaseAddress` read through `dlsym(RTLD_DEFAULT, …)` — a pointer to a pointer, loaded, **never called** — then `mach_vm_region_recurse` from that base, entry by entry while contiguous (up to 1 GiB): size, user tag, pages resident, dirtied and reusable | the region's size (a step of 1, 4, 16, 64, 256 or 1,024 MiB) and its pages in use (resident less reusable) | a handful of kernel calls; safe off the main thread | PARTLY. MEASURED here: the symbol is exported and lies in the framework's `__DATA_DIRTY` segment (`dyld_info`: its offset 0x2C686C10 falls inside that segment's `__common`), so it is data on this OS, as the reimplementations have it (a global the table rewrites at every growth); the `dlsym(RTLD_DEFAULT, …)` idiom is proven in this host (U2 probe). Not shown: that the entries from that base are the whole table (the lookup: one anonymous mmap, remapped over a larger one at each growth, untagged) |
| **The table's own counters (instrument B):** `AGGraphDescription(NULL, ["format": "graph/dict"])` → `counters.bytes` (pages in use × 512) and `counters.max_bytes` | exactly the in-use bytes, process-wide | one call building a small dictionary; MAIN THREAD, at boundaries only | NO — EXTERNAL, medium confidence (one reimplementation; its author marks the counters' source unknown); the signature `(graph-or-NULL, options) -> CFTypeRef` is the reimplementation's. Its own knob and its own leg, so a wrong guess crashes only that leg |
| `AGGraphVMRegionMallocZone` / `AGGraphExternalMallocZone` | unknown | — | Functions on this OS (`__TEXT`, MEASURED); what they return is in no source the lookup found: NOT used |
| `vmmap --summary <pid>` and `heap <pid>` from OUTSIDE, at a probe's HOLD line (`notes/plans/vx-1261/probes/u2-leg.zsh.txt`'s handshake) | region types and malloc zones by name; live instances by class (`NSHostingView`, hosting controllers, sheet hosting views, the models) | seconds each — HOLD lines only | YES for the handshake and both tools on this host (VX-1261 unit 2) |
| `AGGraphGetCounter`, `AGGraphArchiveJSON` | per-graph counts (the lookup: none process-wide; a NULL graph refused), or every graph dumped to a file | needs a graph handle, or costs in proportion to every node | not proposed |
| the SDK's VM tags | — | — | MEASURED: `mach/vm_statistics.h` names no AttributeGraph tag; the probe prints the tag it finds |

**The census line proposed (for a measuring leg now; for every whole run only later):** a background sampler (a `DispatchSourceTimer` on a utility queue, knob-gated, every 0.5 s) printing `U8S t=<monotonic ms> agBase=… agRegionMB=… agResidentMB=… agReusableMB=… agDirtyMB=… footprintMB=…` from instrument A. Off the main thread, it cannot move a turn; it reads the VM map and a variable only. **The number every gate would want from it: pages in use against 1,024 MiB** — the distance to the ceiling, which no RSS or footprint poll can show. The main-thread window census prints only at the probe's own test boundaries. A STANDING line in every whole run would ride the trait's scope (every N tests), which lives in the fenced file (`LeftWindowsLetGo.swift`, changed on Takes & Compare's branch): not before that branch merges, and only after the probe shows which numbers mean something.

## PIECE 3 — what could let SwiftUI's own windows go, test-side (short)

- **Widen the sweep to SwiftUI's sheet and popover windows born in the test, not visible at its end, whose parent is a test-made window the sweep also empties** (`contentViewController = nil`, then `contentView = nil`). VX-229's nine cells: their expectations run INSIDE their own tests (`CommentPanelHostLifecycleTests.swift:426–509`), before the scope's sweep, so their verdicts do not move (TRACED). A window that existed before the test, the app's own scene window and anything presented from it stay untouched (SwiftUI's presentation state for them is still alive). The pin: a test presents a sheet from a test window, dismisses it, awaits; the next test finds the sheet's model released — red without the widening. **Size unknown:** the relay's static census found almost no sheets in the new suites; the probe's end census counts how many SwiftUI windows hold content after a slice. **Blocked by the fence** (the sweep's file is Takes & Compare's until it merges; a pinned checkout may hold no uncommitted tracked change, A-1324-25) — so the probe measures the widening inside its OWN scope only.
- **Dismissing before the end does nothing by itself:** a dismissed sheet's window still holds its content in the runner's pool (VX-229, MEASURED).
- **Per suite:** no hook without editing every suite; not proposed.
- **The DEBUG static hooks:** a test may set them to nil at its end (they are internal statics); bounded (one model each), so measure before building.
- **Must NOT be tried again:** draining, pushing into or popping around the runner's pool (a run-loop pool observer crashed its own host with `AutoreleasePoolPage::badPop`, VX-1261 H2); emptying windows from a process-wide observer in the middle of a test (it would flip VX-229's cells and act inside another window's callback — A-1261-12's reasons); touching a window that existed when the test began.

## PIECE 4 — the measuring probe and its WINDOW PLAN (the main deliverable)

**What I would run first, and why:** `BookOutlineCostTests` alone with the census around it (leg L0r), then the outline rig (leg L0). It answers the coordinator's bar on the biggest page mount there is — what the host keeps after it, before and after the sweep — and in the same few minutes it proves or refutes the one instrument nothing has ever used here: AttributeGraph's own region size and pages in use, which is the distance to the 1 GiB ceiling. Every later leg leans on that instrument; RSS cannot see the table (it falls while the region stays).

**Instrument A, exactly (the probe's one novel read; plain Swift, no app line):**

```swift
// The table's base is a VARIABLE in AttributeGraph (its __DATA_DIRTY segment on this OS): load it, never call it.
nonisolated(unsafe) private let u8BaseSlot = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "AGGraphVMRegionBaseAddress")
    .map { $0.assumingMemoryBound(to: UInt.self) }

/// The region's map entries from the table's base, while contiguous, up to 1 GiB: total size, resident,
/// reusable and dirtied pages, and the tags seen. Read-only kernel calls; safe on any thread.
nonisolated func u8Table() -> String {
    guard let slot = u8BaseSlot else { return "agTable=absent(symbol)" }
    let base = mach_vm_address_t(slot.pointee)
    guard base != 0 else { return "agTable=absent(base 0)" }
    var at = base, size: UInt64 = 0, resident: UInt64 = 0, reusable: UInt64 = 0, dirty: UInt64 = 0
    var tags = Set<UInt32>(), entries = 0
    while entries < 64, at - base < (1 << 30) {
        var address = at, length: mach_vm_size_t = 0, depth: natural_t = 0
        var info = vm_region_submap_info_data_64_t()
        var count = mach_msg_type_number_t(MemoryLayout<vm_region_submap_info_data_64_t>.size / MemoryLayout<natural_t>.size)
        let kr = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                mach_vm_region_recurse(mach_task_self_, &address, &length, &depth, $0, &count)
            }
        }
        guard kr == KERN_SUCCESS else { break }
        // A gap ends the run; the base itself may sit 512 bytes before the first entry (one-based
        // offsets). An entry may also start before `at` (the map merges like entries): count from `at`.
        if address > at, address - at >= (entries == 0 ? 4096 : 1) { break }
        let from = max(address, at)
        let page = UInt64(vm_page_size)
        size += address + length - from; entries += 1; tags.insert(info.user_tag)
        resident += UInt64(info.pages_resident) * page; reusable += UInt64(info.pages_reusable) * page
        dirty += UInt64(info.pages_dirtied) * page
        at = address + length
    }
    let mb = { (b: UInt64) in String(format: "%.1f", Double(b) / 1_048_576) }
    return "agBase=0x\(String(base, radix: 16)) agEntries=\(entries) agRegionMB=\(mb(size)) "
        + "agResidentMB=\(mb(resident)) agReusableMB=\(mb(reusable)) agDirtyMB=\(mb(dirty)) agTags=\(tags.sorted())"
}
```

Reading it: `agRegionMB` should land on 1, 4, 16, 64, 256 or 1,024 (EXTERNAL); anything else means the entries are not the table alone, which the HOLD's `vmmap` settles. Pages in use ≈ resident less reusable; the header says the page counts are the backing object's, so an entry that starts before the base or a remapped object shared with an old region can over-count — the HOLD's `vmmap` is the cross-check. The snippet has not been compiled.

**The tree and products.** A pinned checkout at this branch's commit (A-1324-25; this branch holds main at `41356184a`, whose code equals `3fa5cc415`, the main the crashed effort's leg measured — `git diff 3fa5cc415 41356184a -- . ':!notes'` is empty), the probe files copied in from their kept text, `build-for-testing` (scheme `Variorum`, `platform=macOS`, configuration `Debug`) into the pin's `DerivedData/vx1324-u8-probe`. The QUIET flag checked before the build. Every probe suite skips without `TEST_RUNNER_VX1324_U8=1`.

**The probe files** (ignored scratchpad of the Mac test target; texts kept as `notes/plans/vx-1324/probes/*.swift.txt` when they produce evidence):
1. `AAAVX1324U8StartProbeTests.swift` — one test: the start census (footprint, the AG instruments, the window census) and, with `TEST_RUNNER_VX1324_U8_SAMPLE=1`, starts the background sampler. Its basename sorts first.
2. `ZZVX1324U8OutlineRigProbeTests.swift` — `@Suite(.serialized, .leftWindowsLetGo, .enabled(if: knob))`, the rig: BookOutlineCostTests' capped book and mount copied line for line (`BookOutlineCostTests.swift:48–91` and `:106–143`), with the hosting view a probe subclass that counts its deinit and the `BookViewModel`, `BookStructureModel` and `AppSession` held by weak references only. Tests, in order: `a_baseline` (no mount; census); `b_mount1` … `e_mount4` (each: census at the test's start — what the previous test left after its sweep, by its weak references — then the mount, eight turns, the census AT THE PEAK with the mount alive, then the suite's own `defer`); `f_sheet` (with `TEST_RUNNER_VX1324_U8_SHEET=1`: the mount plus a probe view presenting a SwiftUI `.sheet` that holds a probe model, presented and dismissed with awaited turns, as `BindDoorTests` does); `g_after` (census: did the sheet window keep content, is its model alive); `h_hold` (the final census, then `U8 HOLD-NOW pid=… go=…`). With `TEST_RUNNER_VX1324_U8_WIDEN=1` the suite also carries a probe-file trait that, after each test, empties SwiftUI windows born in that test that are not visible and whose parent is a test-made window (`contentViewController = nil`, then `contentView = nil`) — the candidate release, inside the probe's own scope only.
3. `ZZZVX1324U8EndProbeTests.swift` — the end census, the sampler stopped, a HOLD; with `TEST_RUNNER_VX1324_U8_STATICS=1`, after the first census it sets the app's DEBUG closure hooks to nil (test-side, through `@testable` — they are internal statics), takes ten turns and the census again, then the HOLD. Its basename sorts after the rig and after every real suite (`zzzActiveHostCloseTests.swift`, lowercase, still sorts after it).

**The runner:** a throwaway zsh in the shape of `notes/plans/vx-1261/probes/u2-leg.zsh.txt` (own session, polled), answering each HOLD line with `vmmap --summary <pid>` and `heap <pid>` filtered to hosting views, hosting controllers, sheet hosting views and the probe's classes, refusing unless the pid's executable is this unit's products' `Variorum`, then touching the go-file in the host's own container `tmp/`; the probe waits at most 300 s. Every leg through `Tools/assert-tests-ran` with a fresh bundle and `--expect-at-least`; `-collect-test-diagnostics never` on every leg (targeted, A-1324-7).

**The legs** (not timing legs; no QUIET wanted; they may run beside builds, at the coordinator's word; a held `vx-1324` claim):

| Leg | TYPE array (count) · knobs | `--expect-at-least` | Predicted, before it runs | Minutes |
|---|---|---|---|---|
| L0r | `(AAAVX1324U8StartProbe BookOutlineCostTests ZZZVX1324U8EndProbe)` (3) · `U8=1 U8_SAMPLE=1`, then again with `U8_STATICS=1` | 5 | The real suite alone, as the tree is — the coordinator's bar: what the host keeps after it. Passes (3 + 2 tests). The sampler over its 3.7 s: the AG extent steps up during the cap mount; after the suite the end census shows the suite's window emptied (class `NSWindow`, content nil) and, at the HOLD, `heap` finds no live `BookView` hosting view (READING, the relay's RSS). With `U8_STATICS=1` the end probe also sets the app's DEBUG closure hooks to nil (nine `static var …: ((…) -> …)?` in `Variorum/`, `BindDoorProbe.openShelfDoor` among them) and takes the census again: what one held model costs | 2 |
| L0 | `(ZZVX1324U8OutlineRigProbe)` (1) · `U8=1 U8_SAMPLE=1` | 8 | Passes (8 tests; `f_sheet` and `g_after` run with nothing to read). READING to be shown: after each sweep the previous mount's hosting view, both models and the session are FREED (the relay's RSS falls back), the footprint back within about 100 MB of `a_baseline`. PREDICTED from the lookup (EXTERNAL): the region steps up during the first mount and never comes down. THE MEASUREMENT, not predicted in size: the step it reaches (is ONE 300-note outline already at 256 MiB or 1 GiB?), and the pages in use at `a_baseline`, at each peak and after each sweep — back to the baseline after every mount means freed space is reused (R2's or R3's shape); a floor that climbs mount by mount means something of each mount stays. The instruments' own verdict: each prints a value or "absent" by name | 3 (with the HOLD reads) |
| L0d | `(ZZVX1324U8OutlineRigProbe)` (1) · `U8=1 U8_AGDESC=1` | 8 | Instrument B on its own leg (the signature is a reimplementation's; a wrong guess crashes only this leg, and that is said, not retried): at each boundary, on the main thread, `counters.bytes` and `counters.max_bytes` beside instrument A's pages in use. If they agree, B is the exact count every later census uses | 3 |
| L1a | `(ZZVX1324U8OutlineRigProbe)` (1) · `U8=1 U8_SAMPLE=1 U8_SHEET=1` | 8 | Passes. Without the widening: after `f_sheet`, one SwiftUI sheet window still holds content and its model is alive in `g_after` and at the HOLD (VX-229's chain); the AG in-use bytes do not come all the way back | 3 |
| L1b | the same · `… U8_WIDEN=1` | 8 | Passes. The sheet's model freed in `g_after`; the window census shows it empty; what the AG bytes do then is the widening's size per sheet | 3 |
| L2 | `(AAAVX1324U8StartProbe BindDoorTests BookOutlineCostTests BookViewTests MintArrivalScrollTests TourOfferCardTests ZZZVX1324U8EndProbe)` (7) · `U8=1 U8_SAMPLE=1` | 37 | Each real suite as on main (3 + 11 + 7 + 6 + 8 tests; the tour suite's crash was a bystander's). The sampler's lines over each suite: the AG extent steps up inside `BookOutlineCostTests`' cap mount and stays; in-use bytes fall back after each suite (R2) or keep a rising floor (R1); the end census and `heap` count the SwiftUI windows still holding content (PREDICTED: at least the bind sheet's) and the hosting views alive | 5 |

**Minutes, honestly:** about 21 of legs and holds, plus starts → **asking 30**; L0r and L0 alone are about 6, and are the smallest first leg if the window must be short. **What is forced:** nothing in the product; the only release switched on is the probe's own widening, inside its own suite. **Predicted reds:** none; any red is named and explained.

**After the window:** the probe files deleted (texts kept), the product set deleted, the claim released by the session, the result lines in the ENVIRONMENT TRAPS' form; then THE PROPOSAL's second half: what to build, ruled on numbers.

## PIECE 5 — the lookup's facts (EXTERNAL; one read-only Sonnet lookup, 2026-12-14)

No Apple text exists on any of this. The sources are two reimplementations, both written against AttributeGraph 6.5.1 (macOS 15 era), and third-party reports; this host runs 8.0.76. Sureness is said per line.
- **One table per process**, a singleton every graph and subgraph shares (both reimplementations; high on the code, medium for macOS 27).
- **The region:** one anonymous `mmap`, 1 MiB at first (32 × 64 pages × 512 B); `grow_region` multiplies it by four in 32-bit arithmetic and fails with "exhausted data space" when the product wraps — from 1 GiB, 4 × 2³⁰ wraps to 0. **The ceiling is 1 GiB (2,097,152 pages of 512 B).** At each growth a larger region is mapped and the old contents remapped over it; the old regions are never unmapped. Two other preconditions in the same function are a failed `mmap` ("memory allocation failure (…)") and a failed remap — not ours (MEASURED: our message is "exhausted data space").
- **Pages:** 512 B; a request above 256 B takes a run of `ceil((24 + size) / 512)` CONTIGUOUS pages; when no free run exists the table grows even if scattered pages are free (one reimplementation's scan is correct; the other's has a bug).
- **Edge lists** are power-of-two vectors; a reallocation leaves the old buffer on its subgraph's own free list until that subgraph is cleared. A real-framework crash log on Apple's forums shows the same `add_output_edge → reserve_slow → realloc_bytes → … → alloc_page → grow_region` tail.
- **Reuse:** a subgraph's pages return to the table when the subgraph is destroyed (deferred while invalidation is deferred); whole free 32 KiB chunks are `madvise`d reusable, which returns memory and not address space. **The region never shrinks.**
- **Offsets** are 32-bit, one-based from `base − 512` — what bounds the table.
- **SwiftUI's graphs** share one underlying graph through `AGGraphCreateShared` in one SwiftUI reimplementation (not verified for the real one; it does not matter for the table, which is process-wide).
- **Measuring:** `AGGraphVMRegionBaseAddress` is a global VARIABLE holding the current base, rewritten at each growth (a reimplementation; MEASURED here to be a data symbol). `AGGraphDescription(NULL, ["format": "graph/dict"])` returns `counters: {bytes, max_bytes}`, `bytes` being pages in use × 512, process-wide — one reimplementation, its author unsure where the counters come from: medium. `AGGraphGetCounter` counts per graph only. `AGGraphVMRegionMallocZone` and `AGGraphExternalMallocZone` appear in no source found. The region is untagged (expected; not verified).
- **Environment:** the reimplementations read debug variables (`…_PRINT_CYCLES`, `…_TRAP_CYCLES`, `…_UNMAP_REUSABLE`, a debug server, tracing); only the cycle pair is confirmed for the real framework by a public post; none prints or caps the table.
- **Public reports (third-party):** a test host on macOS 27.2 aborting in `grow_region` after about 960 test cases in one process, green in fresh short runs (its author's "leaked graph" reading unverified); an offscreen render loop aborting after 435 of 452 pictures, fixed by an autorelease pool per picture because closed windows' hosting-view graphs were freed only when a pool drained; deep layout recursion; a hosting view per table cell. No public report quotes "exhausted data space" verbatim.

## FOR THE ORCHESTRATOR

1. **Say the word and the probe's three files and the runner are written as kept text, then copied into a pinned checkout and built** (A-1324-25); no build or test runs before that word. The probe reads one private AttributeGraph variable (MEASURED to be data on this OS) and calls one private function only on its own leg (L0d).
2. **The relay's premise, corrected on its own numbers:** the big page-mounting suites do not keep hundreds of MB after their tests in the two slices measured; those are peaks inside the suites. The crash is the table's own space ("exhausted data space"), capped at 1 GiB of graph data per host by the lookup's reading; freed pages go back to the OS while the region stays at its largest. So a whole-run RSS curve (the one due at about 03:10) can show the host's growth but not how near the table is to its ceiling — instrument A can.
3. **What every gate could carry once the probe has shown instrument A sound:** one sampler line per half-minute (pages in use against 1,024 MiB) from a new test-target file, off the main thread, knob-gated — the early warning the wave lacks. Its home and its knob are yours to rule after the numbers.
4. **Fence:** a widening of the real sweep, and any standing census line, need `LeftWindowsLetGo.swift`, which Takes & Compare has changed on its open branch. Nothing here edits it; the probe measures the widening inside its own scope.

## WHAT I DID NOT VERIFY

- Everything PIECE 5 says about the table's size, growth, reuse and counters: it rests on reimplementations of AttributeGraph 6.5.1; this host runs 8.0.76. What I MEASURED here: the log line, the frames, the export list, and that the region's base is a data symbol.
- That instrument A's entries are the whole table, and that instrument B's signature is right.
- How many DEBUG static hooks hold a model; how many SwiftUI sheet and popover presentations a whole run makes.
