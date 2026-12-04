//
//  PageMoveTrace.swift
//  Variorum (Mac)
//
//  **What a book page did after a mint's arrival, said in the unified log** —
//  DEBUG builds only, and only in a process launched with
//  `VARIORUM_TRACE_PAGE_MOVES=1`. For a few seconds after an arrival starts
//  to land, every move of the page's clip view is logged with the code that
//  made it (the clip's bounds change is posted synchronously inside the
//  scroll that moved it, so the observer's stack IS the mover's), with the
//  arriving row's every report and every other Outline row whose height
//  changed. Subsystem `io.lduarte.Variorum`, category `pagemoves`:
//  `log show --last 5m --info --predicate 'subsystem == "io.lduarte.Variorum" AND category == "pagemoves"'`.
//  Content-free: numbers, a row's short id, code symbols. The record:
//  `notes/plans/vx-1151-execution-plan.md`.
//

#if DEBUG
import AppKit
import Foundation
import OSLog

@MainActor
enum PageMoveTrace {
    /// Read once: the process was launched to trace.
    static let enabled = ProcessInfo.processInfo.environment["VARIORUM_TRACE_PAGE_MOVES"] == "1"

    /// How long after an arrival starts the page is watched.
    static let window: TimeInterval = 4

    private static let log = Logger(subsystem: "io.lduarte.Variorum", category: "pagemoves")
    private static var observer: NSObjectProtocol?
    private static var until = Date.distantPast
    private static var generation = 0
    private static var mark: CGFloat = 0
    private static var arriving: String?
    private static var heights: [String: CGFloat] = [:]

    /// Whether a watch is running now.
    static var watching: Bool { enabled && Date() < until }

    /// A mint's arrival started to land on `anchor`, in the page `scroll`
    /// scrolls. Starts (or restarts) the watch.
    static func arrival(_ anchor: String, scroll: NSScrollView?, viewport: CGFloat?) {
        guard enabled, let scroll else { return }
        stop()
        generation += 1
        let watch = generation
        until = Date().addingTimeInterval(window)
        mark = BookPageScroll.mark(scroll)
        arriving = anchor
        heights = [:]
        let clip = scroll.contentView
        clip.postsBoundsChangedNotifications = true
        let key = scroll.window?.isKeyWindow ?? false
        let responder = scroll.window?.firstResponder.map { String(describing: type(of: $0)) } ?? "none"
        log.notice("""
            arrival \(short(anchor), privacy: .public) mark=\(Int(mark)) viewport=\(Int(viewport ?? -1)) \
            clip=\(Int(clip.bounds.height)) key=\(key) active=\(NSApp.isActive) responder=\(responder, privacy: .public)
            """)
        observer = NotificationCenter.default.addObserver(
            forName: NSView.boundsDidChangeNotification, object: clip, queue: nil
        ) { [weak scroll] _ in
            MainActor.assumeIsolated { moved(scroll) }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + window) {
            MainActor.assumeIsolated {
                guard generation == watch else { return }
                log.notice("end of watch")
                stop()
            }
        }
    }

    /// An Outline row reported (`BookView.outlineAnchorMoved`): the arriving
    /// row's every report; any other row only when its height changed.
    static func row(_ anchor: String, top: CGFloat, height: CGFloat) {
        guard watching else { return }
        let before = heights[anchor]
        heights[anchor] = height
        if anchor == arriving {
            log.notice("""
                arriving top=\(Int(top)) h=\(Int(height)) foot=\(Int(top + height)) \
                was=\(Int(before ?? -1))
                """)
        } else if let before, abs(before - height) > 0.5 {
            log.notice("row \(short(anchor), privacy: .public) top=\(Int(top)) h=\(Int(before))→\(Int(height))")
        }
    }

    private static func moved(_ scroll: NSScrollView?) {
        guard watching, let scroll else { return }
        let now = BookPageScroll.mark(scroll)
        let delta = now - mark
        guard abs(delta) > 0.25 else { return }
        mark = now
        let by = callers(Thread.callStackSymbols.dropFirst(2)).prefix(8).joined(separator: " < ")
        log.notice("move d=\(Int(delta.rounded())) mark=\(Int(now.rounded())) by=\(by, privacy: .public)")
    }

    private static func stop() {
        if let observer { NotificationCenter.default.removeObserver(observer) }
        observer = nil
        until = .distantPast
        arriving = nil
    }

    private static func short(_ anchor: String) -> String {
        String(anchor.prefix(13))
    }

    // MARK: - Who moved it

    /// The stack frames that say who moved the page: this app's own, and
    /// AppKit's or SwiftUI's that name a scroll, a reveal, a responder or a
    /// landing — demangled, the image first. A test's recorder reads them
    /// too (`LanePlusLandingTests`' `PageMoves`).
    static func callers<S: Sequence>(_ symbols: S) -> [String] where S.Element == String {
        symbols.compactMap(readable)
    }

    private static let keywords = [
        "scroll", "Scroll", "Responder", "Selected", "Visible", "reveal", "Reveal", "Landing", "landing",
        "KeepHome", "Caret", "caret", "Typewriter", "proxy", "Proxy",
    ]

    /// One stack line as `<image> <symbol>`, or nil for a frame that names
    /// neither this app's code nor a scroll-ish act (or is a test bundle's).
    private static func readable(_ line: String) -> String? {
        let parts = line.split(separator: " ", omittingEmptySubsequences: true)
        guard parts.count >= 4 else { return nil }
        let image = String(parts[1])
        if image.contains("Tests") { return nil }
        let named = demangle(parts[3...].joined(separator: " "))
        guard image.contains("Variorum") || keywords.contains(where: { named.contains($0) }) else { return nil }
        return "\(image) \(named.prefix(160))"
    }

    private typealias Demangle = @convention(c) (
        UnsafePointer<CChar>?, Int, UnsafeMutablePointer<CChar>?, UnsafeMutablePointer<Int>?, UInt32
    ) -> UnsafeMutablePointer<CChar>?

    private static let demangler: Demangle? = {
        guard let handle = dlopen(nil, RTLD_NOW), let symbol = dlsym(handle, "swift_demangle") else { return nil }
        return unsafeBitCast(symbol, to: Demangle.self)
    }()

    private static func demangle(_ symbol: String) -> String {
        let token = symbol.split(separator: " ").first.map(String.init) ?? symbol
        guard token.hasPrefix("$s"), let demangler,
              let result = token.withCString({ demangler($0, strlen($0), nil, nil, 0) })
        else { return symbol }
        defer { free(result) }
        return String(cString: result)
    }
}
#endif
