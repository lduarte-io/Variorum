import Foundation
import GRDB
import Testing
@testable import VariorumCore

// VX-1188 — the Timeline's three stamp lenses (Entry date, Last touched, Major
// revision) list the notes of the wing she stands in (`Queries.timelinePage`'s
// `wingID`, through `wingScope`), as its total lens already did. A note whose
// wing is gone is Home's. The new parameter defaults to the store-wide answer,
// so the shipped pins (`TagTimelineQueryTests`, `PerfBenchmarkTests`) read it
// unmodified. The pre-fix tree has no such parameter, so this suite's red is
// the behavioural revert the record names (the scope dropped from the query).

private let orders: [Queries.TimelineOrder] = [.entryDate, .lastTouched, .lastMajorRevision]

@Suite("VX-1188 — the Timeline's stamp lenses page one wing")
struct TimelineWingScopeTests {
    private struct World {
        let studio: String
    }

    /// Notes on interleaved days: Home's on odd days, Studio's on even ones,
    /// and one note stored in a wing whose row is gone (day 8). Every note
    /// carries all three stamps on its day, written raw so the stamps are the
    /// world's and not the clock's.
    private func world(_ ops: Operations, _ db: AppDatabase) throws -> World {
        let studio = try ops.createWing(name: "Studio")
        let gone = try ops.createWing(name: "Gone")
        var notes: [(id: String, day: Int)] = []
        for day in [1, 3, 5, 7] { notes.append((try ops.createPost(title: "h\(day)").id, day)) }
        for day in [2, 4, 6] { notes.append((try ops.createPost(title: "s\(day)", wingId: studio.id).id, day)) }
        notes.append((try ops.createPost(title: "g8", wingId: gone.id).id, 8))
        try db.write { db in
            for note in notes {
                let day = String(format: "2026-07-%02d", note.day)
                let stamp = "\(day)T12:00:00.000Z"
                try db.execute(
                    sql: """
                        UPDATE container SET entry_date = ?, last_touched_at = ?, last_major_revision_at = ?
                        WHERE id = ?
                        """,
                    arguments: [day, stamp, stamp, note.id])
            }
            try db.execute(
                sql: "UPDATE wing SET deleted_at = '2026-06-30T00:00:00.000Z' WHERE id = ?", arguments: [gone.id])
        }
        return World(studio: studio.id)
    }

    private func titles(
        _ db: AppDatabase, _ order: Queries.TimelineOrder, wing: String?,
        after: Queries.TimelineItem? = nil, limit: Int = 50
    ) throws -> [Queries.TimelineItem] {
        try db.read { try Queries.timelinePage($0, order: order, after: after, limit: limit, wingID: wing) }
    }

    /// Each stamp lens pages one wing: Home's notes and the gone wing's (read
    /// as Home's), never Studio's; Studio's alone; and no wing is the shipped
    /// store-wide answer.
    @Test func eachStampLensPagesOneWing() throws {
        try withOperations { ops, db in
            let w = try world(ops, db)
            for order in orders {
                #expect(try titles(db, order, wing: "").map(\.title) == ["g8", "h7", "h5", "h3", "h1"], "\(order)")
                #expect(try titles(db, order, wing: w.studio).map(\.title) == ["s6", "s4", "s2"], "\(order)")
                #expect(try titles(db, order, wing: nil).count == 8, "\(order): no wing is every wing")
            }
        }
    }

    /// The keyset seek holds across rows of other wings: paging Home two at a
    /// time walks past Studio's rows and returns every Home row once, in order.
    @Test func theKeysetSeekPagesAcrossOtherWingsRows() throws {
        try withOperations { ops, db in
            _ = try world(ops, db)
            for order in orders {
                var seen: [String] = []
                var last: Queries.TimelineItem?
                for _ in 0..<5 {
                    let page = try titles(db, order, wing: "", after: last, limit: 2)
                    guard let tail = page.last else { break }
                    seen += page.compactMap(\.title)
                    last = tail
                }
                #expect(seen == ["g8", "h7", "h5", "h3", "h1"], "\(order)")
            }
        }
    }
}
