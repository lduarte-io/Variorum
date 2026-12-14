//
//  zzzAAGraphTableAlarmTests.swift
//  VariorumTests
//
//  One line at the end of a hosted run saying how full SwiftUI's graph table is. It asserts
//  nothing: a reading, never a verdict (VX-1363).
//
//  What the table is. AttributeGraph keeps every SwiftUI graph of the process in one table, a
//  region that grows fourfold (1, 4, 16, 64, 256 MiB) and never shrinks; a host whose table has
//  to grow past its last step stops with "precondition failure: exhausted data space". So the
//  step at the end of a host's life is the largest that host ever needed, and the pages in use are
//  what it left alive in the table. In a host that ran one page-mounting suite they read about
//  1 MiB once its page mount was let go, and about 20 MiB more for each 300-note book page kept; a
//  whole run's let-go level is higher, and is what its own first lines will show. When the runner
//  has restarted the host after a crash, the line reads only that last host: the process id and
//  the host's age it prints are what show it. The ceiling the line names, 1,024 MiB, is an outside
//  reading (reimplementations of an older version of the library: the growth after 1 GiB
//  overflows a 32-bit size).
//
//  How it is read, as measured on macOS 27.0.1 with AttributeGraph 8.0.76. The library exports
//  the table's base address as a variable in its data segment, `AGGraphVMRegionBaseAddress`,
//  rewritten at each growth; it is loaded here and never called. From that address the table is
//  a run of untagged map entries whose sizes add up to exactly one step — at the 64 MiB step four
//  entries of 1, 3, 12 and 48 MiB (each growth keeping the old contents at its front, in the
//  outside reading) — and other mappings, untagged ones among them, can follow it with no gap.
//  So the walk takes entries that touch, from one that begins exactly at the base, carrying the
//  first one's tag, and the table is the last step their running sum lands on exactly. A
//  per-page query over that step counts the pages in use: present and not given back as reusable.
//  A page the compressor holds is not counted, so under memory pressure the figure can read low;
//  the step is the reading that cannot. Such pages are printed as their own figure when there are
//  any and never added in, because they may be pages the table has already let go: on a host under
//  pressure, 11.5 MiB the table had given back read as held by the compressor. Read from outside
//  against a forked copy of the host (`vmmap -forkCorpse`), the mapping at the base is the one
//  vmmap names after the table's malloc zone, and these pages in use run about 10–25% above that
//  zone's bytes allocated, since a page counts whole once any of its bytes is live: an alarm, not
//  an account.
//
//  Its file name sorts after every other file of the target today and before the active-host
//  close, in byte order and without case alike (`zzzAA` before `zzzAc`; the order rule is in
//  `AAAActiveHostHoldTests.swift`'s header); nothing pins that place. It makes no window, writes
//  no default or file, forks nothing and calls nothing private: a variable read and read-only
//  kernel calls on this process.
//

import Darwin
import Foundation
import Testing

@Suite("The graph table at the end of the run: how near the host came to its ceiling")
struct GraphTableAlarmTests {
    /// Prints the line. There is no expectation in it, so it can fail nothing.
    @Test func theGraphTableAtTheEndOfTheRun() {
        print(GraphTableReading.now().line)
        fflush(nil)
    }
}

/// One reading of AttributeGraph's table from this process's own VM map.
private struct GraphTableReading {
    /// The table's steps, smallest first: 1 MiB times a power of four, up to the ceiling.
    static let steps: [UInt64] = [1, 4, 16, 64, 256, 1024].map { UInt64($0) << 20 }
    /// The walk stops after this many entries, or at the ceiling, whichever comes first.
    static let entryLimit = 64

    var system = ""
    /// This host's process id and how long it has run: after a restart, the line reads only this host.
    var host = ""
    /// Why there is no reading, said by name; nil when there is one.
    var unread: String?
    var base: UInt64 = 0
    var step: UInt64 = 0
    var entries = 0
    var pageSize: UInt64 = 0
    var pageQuery: kern_return_t = KERN_SUCCESS
    var pagesInUse = 0
    /// The index of the highest page in use from the base; -1 when none is.
    var highestPageInUse = -1
    /// Pages of the step the compressor holds, live or already let go; never added to those in use.
    var pagesCompressed = 0

    var line: String {
        if let unread = unread { return "graph table: not read — \(unread) (\(system))" }
        let head = "graph table: step \(step >> 20) of 1,024 MiB (that ceiling is an outside reading)"
        let tail = "(\(entries) map entries from 0x\(String(base, radix: 16)); \(host); \(system))"
        guard pageQuery == KERN_SUCCESS else {
            return "\(head); its pages not read, kern_return \(pageQuery) \(tail)"
        }
        let top = highestPageInUse < 0
            ? "no page in use"
            : "the highest page in use ends at \(Self.mib(UInt64(highestPageInUse + 1) * pageSize)) MiB"
        let compressed = pagesCompressed == 0
            ? ""
            : "; \(Self.mib(UInt64(pagesCompressed) * pageSize)) MiB more held by the compressor, live or let go"
        return "\(head); \(Self.mib(UInt64(pagesInUse) * pageSize)) MiB in use now, \(top)\(compressed) \(tail)"
    }

    static func now() -> GraphTableReading {
        var reading = GraphTableReading()
        let os = ProcessInfo.processInfo.operatingSystemVersion
        reading.system = "macOS \(os.majorVersion).\(os.minorVersion).\(os.patchVersion)"
        reading.pageSize = UInt64(getpagesize())
        reading.host = "pid \(getpid()), host up " + (Self.hostAge().map { "\(Int($0)) s" } ?? "for an unread time")
        // The handle -2 is RTLD_DEFAULT: every image of the process.
        guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "AGGraphVMRegionBaseAddress") else {
            reading.unread = "this process has no AGGraphVMRegionBaseAddress"
            return reading
        }
        reading.base = UInt64(symbol.load(as: UInt.self))
        guard reading.base != 0 else {
            reading.unread = "AGGraphVMRegionBaseAddress holds no base"
            return reading
        }
        reading.walk()
        if reading.unread == nil { reading.queryPages() }
        return reading
    }

    /// Sets the step: entries that touch, from one beginning exactly at the base, all carrying the
    /// first one's tag; the table ends at the last step their running sum lands on. A mapping with
    /// the same tag that follows the table with no gap is walked, and counted only if the running
    /// sum lands exactly on a later step at its end.
    private mutating func walk() {
        let ceiling = Self.steps[Self.steps.count - 1]
        var next = base
        var walked: UInt64 = 0
        var tag: UInt32?
        var count = 0
        while count < Self.entryLimit, walked < ceiling {
            guard let entry = Self.mapEntry(at: next), entry.start == next else { break }
            if let known = tag, entry.tag != known { break }
            tag = entry.tag
            walked += entry.size
            count += 1
            if Self.steps.contains(walked) {
                step = walked
                entries = count
            }
            next = entry.start + entry.size
        }
        guard step == 0 else { return }
        let at = "0x\(String(base, radix: 16))"
        unread = count == 0
            ? "no map entry begins at the table's base \(at)"
            : "the \(count) map entries from the table's base \(at) add up to no step (\(Self.mib(walked)) MiB)"
    }

    /// The pages of the step in use (present and not reusable), and apart from them those the
    /// compressor holds (paged out; a page never reports both).
    private mutating func queryPages() {
        let start = base
        let length = step
        let pages = Int(length / pageSize)
        var dispositions = [Int32](repeating: 0, count: pages)
        var filled = mach_vm_size_t(pages)
        let result = dispositions.withUnsafeMutableBufferPointer { buffer in
            mach_vm_page_range_query(
                mach_task_self_, mach_vm_offset_t(start), mach_vm_size_t(length),
                mach_vm_address_t(UInt(bitPattern: buffer.baseAddress)), &filled)
        }
        pageQuery = result
        guard result == KERN_SUCCESS else { return }
        let present = Int32(VM_PAGE_QUERY_PAGE_PRESENT)
        let pagedOut = Int32(VM_PAGE_QUERY_PAGE_PAGED_OUT)
        let givenBack = Int32(VM_PAGE_QUERY_PAGE_REUSABLE)
        for index in 0..<min(Int(filled), pages) {
            let disposition = dispositions[index]
            if disposition & present != 0 {
                if disposition & givenBack == 0 {
                    pagesInUse += 1
                    highestPageInUse = index
                }
            } else if disposition & pagedOut != 0 {
                pagesCompressed += 1
            }
        }
    }

    /// The map entry holding `address`, or the first one above it; nil past the last.
    private static func mapEntry(at address: UInt64) -> (start: UInt64, size: UInt64, tag: UInt32)? {
        var start = mach_vm_address_t(address)
        var size: mach_vm_size_t = 0
        var depth: natural_t = 0
        var info = vm_region_submap_info_data_64_t()
        var count = mach_msg_type_number_t(
            MemoryLayout<vm_region_submap_info_data_64_t>.size / MemoryLayout<natural_t>.size)
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                mach_vm_region_recurse(mach_task_self_, &start, &size, &depth, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return nil }
        return (UInt64(start), UInt64(size), info.user_tag)
    }

    /// Seconds since this process started, from the start time the kernel keeps for it; nil if unread.
    private static func hostAge() -> Double? {
        var info = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        var name: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        let result = name.withUnsafeMutableBufferPointer { buffer in
            sysctl(buffer.baseAddress, u_int(buffer.count), &info, &size, nil, 0)
        }
        guard result == 0, size > 0 else { return nil }
        let started = info.kp_proc.p_un.__p_starttime
        return Date().timeIntervalSince1970 - (Double(started.tv_sec) + Double(started.tv_usec) / 1_000_000)
    }

    static func mib(_ bytes: UInt64) -> String {
        String(format: "%.1f", Double(bytes) / 1_048_576)
    }
}
