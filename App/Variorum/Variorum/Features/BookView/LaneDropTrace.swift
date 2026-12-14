//
//  LaneDropTrace.swift
//  Variorum (Mac)
//
//  **What a book's note drag did, said in the unified log** — DEBUG builds
//  only, and only in a process launched with `VARIORUM_TRACE_DROPS=1`. A
//  hosted test cannot drive a real drag (`EmptyLaneDropTests`' note), so the
//  live app says its own story: the mouse button going down and up (a local
//  event monitor, started when a book's structure model is made), a drag's
//  payload being made (the drag beginning) and whether the lane move's flight
//  record was fresh or kept, the planner's lit set landing, every drop
//  target's hover on and off, every drop delivered and what its handler
//  answered, the one dispatcher's road, the lane move's outcome, and each
//  delivery of the book's entries. Subsystem `io.lduarte.Variorum`, category
//  `drops`:
//  `log show --last 5m --info --predicate 'subsystem == "io.lduarte.Variorum" AND category == "drops"'`.
//  Content-free: a note's or chapter's short id, a lane's key, a face's name,
//  numbers and points. The record: `notes/plans/vx-1232/batch-2-drags.md`.
//

#if DEBUG
import AppKit
import Foundation
import OSLog
import VariorumCore

@MainActor
enum LaneDropTrace {
    /// Read once: the process was launched to trace.
    static let enabled = ProcessInfo.processInfo.environment["VARIORUM_TRACE_DROPS"] == "1"

    private static let log = Logger(subsystem: "io.lduarte.Variorum", category: "drops")
    private static var mouseWatch: Any?

    /// Starts the mouse-button watch once per process (a book's structure
    /// model being made calls it); nothing while not tracing.
    static func start() {
        guard enabled, mouseWatch == nil else { return }
        mouseWatch = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .leftMouseUp]) { event in
            let point = NSEvent.mouseLocation
            let what = event.type == .leftMouseDown ? "down" : "up"
            log.notice("mouse \(what, privacy: .public) at \(Int(point.x)),\(Int(point.y))")
            return event
        }
        log.notice("trace on")
    }

    /// One line, when tracing.
    static func note(_ line: @autoclosure () -> String) {
        guard enabled else { return }
        // Evaluated here: the log's interpolation keeps its arguments as
        // escaping closures, and `line` is not one.
        let text = line()
        log.notice("\(text, privacy: .public)")
    }

    /// A note's or chapter's short id.
    nonisolated static func short(_ id: String) -> String { String(id.prefix(8)) }

    /// What a drop's items carry: `post:<id>`, `chapter:<id>`, or `foreign`.
    nonisolated static func payload(_ items: [String]) -> String {
        guard let raw = items.first else { return "none" }
        switch BookStructureModel.BookDrag.decode(raw) {
        case .post(let id)?: return "post:" + short(id)
        case .chapter(let id)?: return "chapter:" + short(id)
        case nil: return "foreign"
        }
    }

    /// A drop site, as the dispatcher reads it.
    nonisolated static func site(_ site: BookStructureModel.PostDropSite) -> String {
        switch site {
        case .chapter(let key): return "heading:" + (BookLanes.index(ofKey: key).map { BookLanes.key($0) } ?? short(key))
        case .post(let id): return "note:" + short(id)
        case .unfiled: return "unfiled"
        }
    }

    /// A lane move's destination.
    nonisolated static func destination(_ destination: GatheringLanes.Destination) -> String {
        switch destination {
        case .lane(let index): return BookLanes.key(index)
        case .unfiled: return "unfiled"
        }
    }
}
#endif
