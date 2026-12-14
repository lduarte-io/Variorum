//
//  LibraryCatalogEventWait.swift
//  VariorumTests
//
//  The wait for an act's EVENT in the suites that mount `LibraryCatalogView`
//  on their own — the Library controls rig's wait (`LibraryControlsFlowTests`)
//  in a shape those suites share. A wait turns (`HostedEventWait.turn`: the
//  forced draw, then the awaits where main-queue blocks, the listing's read
//  and the theme's emission land) until the act's own event has landed, the
//  catalog's listing reads have all landed (no read in flight, the newest
//  question listed) and the theme store holds the test's settings — and then
//  until what the test reads next, and every model fact these suites' acts
//  move, read the same across one more turn, each read taken after a forced
//  draw. A read that lands, a changed frame, a re-drawn slot or pixel each
//  earn another turn; the test's reads after a wait follow its last forced
//  draw with no await between. Minimum two turns; one wall-clock bound, whose
//  expiry fails the test by name at the wait, apart from its claim.
//
//  Nothing these suites read runs on a clock. The catalog's clocks move rows
//  and pages — the paging rest and the next page, the place memory's rest
//  watch — and a listing shorter than a page asks no next page (Table 1 of
//  `notes/plans/vx-1260/unit-4-waits.md`, C7–C8).
//
//  Three knobs, each off in every ordinary run and passed by no gate:
//  `VARIORUM_LIBRARY_FIXED_SETTLE=1` runs, in each wait's place, the fixed
//  settle it replaced (the like-for-like measure on one product set);
//  `VARIORUM_LIBRARY_WAIT_AUDIT=1` keeps turning after each wait for that
//  settle's length and records an issue by name if anything the wait read
//  moved; `VARIORUM_LIBRARY_WAIT_LISTING_HOLD=<ms>|never` holds the listing
//  reads the test did not ask and await itself (`ListingHold`).
//

import AppKit
import Foundation
import Testing
@testable import Variorum
import VariorumCore

@MainActor
final class LibraryCatalogEventWait {
    nonisolated static let fixedSettle =
        ProcessInfo.processInfo.environment["VARIORUM_LIBRARY_FIXED_SETTLE"] == "1"
    nonisolated static let audit =
        ProcessInfo.processInfo.environment["VARIORUM_LIBRARY_WAIT_AUDIT"] == "1"

    /// **The forcing that shows a wait cannot read early.** Every listing read
    /// the test did not ask and await itself (the mount's own) is held past
    /// its database answer through the model's own DEBUG seam,
    /// `listingAnswerGate` (awaited after the answer and before the
    /// generation guard): a number of milliseconds makes the event late, and
    /// the suite still passes, later; `never` withholds it, and the first
    /// wait on it fails by name at its bound.
    @MainActor
    final class ListingHold {
        enum Mode: Equatable {
            case late(milliseconds: Int)
            case never
        }

        let mode: Mode?
        /// The generations of the reads the test asks and awaits itself —
        /// never held (a held read the test awaits would stall the act, not
        /// the wait).
        var testsOwn: Set<Int> = []
        /// Reads held so far, and the held reads that have landed.
        private(set) var held = 0
        private(set) var released = 0

        init(_ value: String?) {
            switch value {
            case nil: mode = nil
            case "never": mode = .never
            case let value?: mode = Int(value).map { .late(milliseconds: $0) }
            }
        }

        func gate(_ generation: Int) async {
            guard let mode, !testsOwn.contains(generation) else { return }
            held += 1
            switch mode {
            case .late(let milliseconds):
                try? await Task.sleep(for: .milliseconds(milliseconds))
            case .never:
                // Past every bound a wait has, so the read is never seen; the
                // view's teardown cancels its task and ends the sleep early.
                try? await Task.sleep(for: .seconds(60))
            }
            released += 1
        }
    }

    /// What one turn's read holds: the test's own reads and the model's facts.
    nonisolated struct Still<Reads: Equatable>: Equatable, CustomStringConvertible {
        let reads: Reads
        let facts: String
        var description: String { "\(reads) · \(facts)" }
    }

    let window: NSWindow
    let hosting: NSView
    let model: LibraryCatalogModel
    let theme: ThemeStore
    /// What the theme store must hold before a read: the settings the test
    /// wrote, as the store's first emission brings them (until then it holds
    /// the placeholder, whose tokens are not the voice's).
    let settings: Queries.ThemeSettings
    let hold: ListingHold
    private(set) var waits: [(event: String, seconds: TimeInterval, turns: Int)] = []
    private(set) var audited = 0
    private(set) var movedAfterTheWait: [String] = []

    /// Made after the window and its catalog are built and before the first
    /// wait — no listing read can reach its answer before the test's first
    /// await, so the hold is in place for the mount's own read.
    init(
        window: NSWindow, hosting: NSView, model: LibraryCatalogModel,
        theme: ThemeStore, settings: Queries.ThemeSettings
    ) {
        self.window = window
        self.hosting = hosting
        self.model = model
        self.theme = theme
        self.settings = settings
        hold = ListingHold(ProcessInfo.processInfo.environment["VARIORUM_LIBRARY_WAIT_LISTING_HOLD"])
        #if DEBUG
        if hold.mode != nil {
            model.listingAnswerGate = { [hold] generation in await hold.gate(generation) }
        }
        #endif
    }

    /// The test's own search, asked and awaited — exempt from the hold by its
    /// generation (`read` bumps it before its first suspension).
    func search() async {
        hold.testsOwn.insert(model.searchGeneration + 1)
        await model.search()
    }

    /// The catalog's listing reads have all landed and the theme store holds
    /// the test's settings.
    var catalogLanded: Bool {
        model.listedGeneration == model.searchGeneration
            && model.listedQuestion == model.askedQuestion
            && theme.settings == settings
    }

    /// Every model fact these suites' acts move, and whether the theme landed:
    /// equal across a turn means no read began or landed between.
    private func facts() -> String {
        "generation \(model.searchGeneration)/\(model.listedGeneration)"
            + " question \(model.askedQuestion)/\(model.listedQuestion)"
            + " query \"\(model.query)\" scope \(model.scope) listed \(model.searchState.scope)"
            + " searching \(model.isSearching) field open \(model.searchFieldOpened)"
            + " theme \(theme.settings == settings ? "landed" : "NOT landed")"
    }

    /// **The one wait, failing the test by name when its bound expires** (and
    /// ending it there: every later act would wait on the same missing
    /// event). `seconds` is the fixed settle this wait replaced: the knob's
    /// road, and the audit's span.
    func settle<Reads: Equatable>(
        _ event: String, old seconds: TimeInterval,
        until landed: () -> Bool = { true }, reads: () -> Reads
    ) async throws {
        if Self.fixedSettle {
            await Self.fixed(window, hosting, seconds)
            return
        }
        let (failure, returned) = await wait(event, until: landed, reads: reads)
        try #require(failure == nil, "\(failure ?? "")")
        if Self.audit, let returned { await auditAfter(event, seconds, returned: returned, reads: reads) }
    }

    /// Turns until the act's event and the catalog's reads have landed and
    /// the reads held across one more turn: nil and what it returned on, or
    /// what it last saw, for the caller to fail by name.
    private func wait<Reads: Equatable>(
        _ event: String, until landed: () -> Bool, reads: () -> Reads
    ) async -> (failure: String?, returned: Still<Reads>?) {
        let start = Date()
        let deadline = start.addingTimeInterval(HostedEventWait.bound)
        let heldBefore = hold.held
        var previous: Still<Reads>?
        var turns = 0
        repeat {
            await HostedEventWait.turn(window, hosting)
            HostedEventWait.draw(window, hosting)
            turns += 1
            let now = Still(reads: reads(), facts: facts())
            if landed() && catalogLanded {
                if now == previous {
                    waits.append((event, Date().timeIntervalSince(start), turns))
                    if hold.held > heldBefore {
                        print("[library waits hold] \(event) · waited \(HostedEventWait.ms(since: start)) ms for \(hold.held - heldBefore) held read(s) · released \(hold.released) of \(hold.held)")
                    }
                    return (nil, now)
                }
                previous = now
            } else {
                previous = nil
            }
        } while Date() < deadline
        let failure = "\(event): not landed and held still within \(Int(HostedEventWait.bound)) s"
            + " — the act's event \(landed() ? "landed" : "NOT landed");"
            + " reads asked/listed generation \(model.searchGeneration)/\(model.listedGeneration),"
            + " question \(model.askedQuestion)/\(model.listedQuestion);"
            + " the theme \(theme.settings == settings ? "landed" : "NOT landed");"
            + " held reads \(hold.held), released \(hold.released);"
            + " last \(previous ?? Still(reads: reads(), facts: facts()))"
        return (failure, nil)
    }

    /// The audit: turning on for the replaced settle's length after the wait
    /// returned, and an issue by name at the first turn whose read differs
    /// from what the wait returned on.
    private func auditAfter<Reads: Equatable>(
        _ event: String, _ seconds: TimeInterval, returned: Still<Reads>, reads: () -> Reads
    ) async {
        let end = Date().addingTimeInterval(seconds)
        var moved: Still<Reads>?
        repeat {
            await HostedEventWait.turn(window, hosting)
            HostedEventWait.draw(window, hosting)
            let now = Still(reads: reads(), facts: facts())
            if moved == nil, now != returned { moved = now }
        } while Date() < end
        audited += 1
        if let moved {
            movedAfterTheWait.append(event)
            Issue.record("\(event): MOVED after the wait returned — \(returned) → \(moved)")
        }
    }

    /// The test's one line: how many waits, their seconds, the slowest.
    func summary(_ label: String) -> String {
        guard !Self.fixedSettle else { return "[library waits] \(label) · the fixed settles (the knob)" }
        let total = waits.reduce(0) { $0 + $1.seconds }
        let turns = waits.map(\.turns).sorted()
        let slowest = waits.max { $0.seconds < $1.seconds }
        return "[library waits] \(label) · \(waits.count) waits · \(String(format: "%.2f", total)) s"
            + " · turns median \(turns.isEmpty ? 0 : turns[turns.count / 2]) max \(turns.last ?? 0)"
            + " · slowest \(slowest.map { "\($0.event) \(String(format: "%.3f", $0.seconds)) s" } ?? "—")"
            + (Self.audit ? " · audited \(audited), moved after the wait \(movedAfterTheWait.count)" : "")
    }

    /// The fixed settle each wait replaced, as those suites wrote it: the
    /// forced draw, a 30-ms pump, a yield and a 20-ms sleep, until the time
    /// is up.
    static func fixed(_ window: NSWindow, _ hosting: NSView, _ seconds: TimeInterval) async {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline {
            hosting.layoutSubtreeIfNeeded()
            window.layoutIfNeeded()
            window.displayIfNeeded()
            HostedEventWait.pump(0.03)
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    /// **What the view draws, as `cacheDisplay` renders it** — a read for a
    /// suite whose claim is pixels: equal when every byte is, but for one
    /// rectangle the caller may leave out (a clock's own frame, named at the
    /// call). With no rectangle, or an empty one, every byte is compared.
    nonisolated struct DrawnBitmap: Equatable, CustomStringConvertible {
        /// A rectangle in the bitmap's pixels (rows counted from the top, as
        /// `bitmapData` stores them and `colorAt` reads them).
        struct Pixels: Equatable {
            let columns: Range<Int>
            let rows: Range<Int>
        }

        let rep: NSBitmapImageRep
        let leftOut: Pixels?

        /// `frame` is in the view's own points (top-left origin, the frame
        /// oracles' space), rounded outward to whole pixels.
        @MainActor
        static func capture(_ view: NSView, leavingOut frame: CGRect? = nil) -> DrawnBitmap? {
            guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
            view.cacheDisplay(in: view.bounds, to: rep)
            var leftOut: Pixels?
            if let frame, !frame.isEmpty, view.bounds.width > 0 {
                let scale = CGFloat(rep.pixelsWide) / view.bounds.width
                let left = max(0, Int((frame.minX * scale).rounded(.down)))
                let right = min(rep.pixelsWide, Int((frame.maxX * scale).rounded(.up)))
                let top = max(0, Int((frame.minY * scale).rounded(.down)))
                let bottom = min(rep.pixelsHigh, Int((frame.maxY * scale).rounded(.up)))
                // A frame wholly outside the bitmap leaves nothing out.
                if left < right, top < bottom { leftOut = Pixels(columns: left..<right, rows: top..<bottom) }
            }
            return DrawnBitmap(rep: rep, leftOut: leftOut)
        }

        static func == (a: DrawnBitmap, b: DrawnBitmap) -> Bool {
            guard a.leftOut == b.leftOut,
                  a.rep.pixelsWide == b.rep.pixelsWide, a.rep.pixelsHigh == b.rep.pixelsHigh,
                  a.rep.bytesPerRow == b.rep.bytesPerRow, a.rep.bitsPerPixel == b.rep.bitsPerPixel,
                  a.rep.bitsPerPixel % 8 == 0,
                  a.rep.bitmapFormat == b.rep.bitmapFormat, !a.rep.isPlanar, !b.rep.isPlanar,
                  let left = a.rep.bitmapData, let right = b.rep.bitmapData
            else { return false }
            guard let out = a.leftOut else {
                return memcmp(left, right, a.rep.bytesPerRow * a.rep.pixelsHigh) == 0
            }
            let row = a.rep.bytesPerRow
            let pixel = a.rep.bitsPerPixel / 8
            for y in 0..<a.rep.pixelsHigh {
                let start = y * row
                if !out.rows.contains(y) {
                    if memcmp(left + start, right + start, row) != 0 { return false }
                    continue
                }
                // The row's bytes before the rectangle and after it.
                let before = out.columns.lowerBound * pixel
                let after = out.columns.upperBound * pixel
                if memcmp(left + start, right + start, before) != 0 { return false }
                if memcmp(left + start + after, right + start + after, row - after) != 0 { return false }
            }
            return true
        }

        var description: String {
            "bitmap \(rep.pixelsWide)×\(rep.pixelsHigh)"
                + (leftOut.map { " leaving out columns \($0.columns) rows \($0.rows)" } ?? "")
        }
    }
}
