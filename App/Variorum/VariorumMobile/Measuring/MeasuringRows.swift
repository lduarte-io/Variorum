//
//  MeasuringRows.swift
//  VariorumMobile
//
//  VM-297 — THE NOTE'S ROWS READ FRESH FROM THE LIBRARY: once the note has opened, when
//  every save has landed, when an act's render is done, and after the note was left.
//  This file is compiled into the measuring build only (`MEASURING_BUILD`, the phone
//  target's Debug configuration on the measuring branch).
//
//  A reading is asked of the pool's READERS, never of its writer, and is begun off the
//  main thread, so no key waits for one and none waits for a save. It can therefore be
//  answered a little after the moment it belongs to, and by then more may have landed:
//  its line stands at the moment it was asked for and says how much later it was
//  answered.
//
//  The opening's is asked for only when the editor has its own first reading, so that
//  the record never stands before the opening it records: it is the library as it stood
//  just after (`MeasuringRecorder.readTheRows`; R-B39).
//
//  The reader outlives its visit, because the visit ends with the editor's own leaving
//  and the last reading is due once the leaving's quiet savepoint has landed too.
//
//  A short note is told whole. A long one is told by the blocks the visit touched, the
//  ones that differ from the last reading, and their neighbours; the rest, which are as
//  they were, by a count and a checksum.
//  (`notes/plans/vm-297-phone-editor-measuring-build.md`, 6.2 item 13, R-B26.)
//

#if MEASURING_BUILD

import CryptoKit
import Foundation
import GRDB
import VariorumCore

// MARK: - One reading

nonisolated struct MeasuringRowsReading: Sendable {
    struct Take: Sendable {
        let id: String
        /// The page's: the block's chosen take, or its default where none is chosen.
        let isShown: Bool
        let isArchived: Bool
        let isLocked: Bool
        let label: String?
        let text: MeasuringTold
        let commits: Int
        let quietCommits: Int
    }

    struct Block: Sendable {
        /// Counted from 1.
        let place: Int
        let id: String
        let takes: [Take]
    }

    /// Where a block is that the visit saw and the note no longer places.
    enum Gone: Equatable, Sendable { case deleted, placedNowhere, inAnotherNote, noRow }

    let placed: Int
    let blocks: [Block]
    /// Concerned blocks past the most that are told.
    let leftOut: Int
    /// The checksum of the blocks not told, over their ids, the takes shown and the texts; nil when every block is told.
    let rest: String?
    let gone: [(id: String, how: Gone)]
    let goneInAll: Int
    /// Of every live take of every placed block.
    let commits: Int
    /// What the reading cost the library, in rows fetched.
    let rows: Int

    /// What the last reading saw, for the next one to be held against.
    struct Before: Sendable {
        var order: [String] = []
        /// Block id to the take shown.
        var shown: [String: String] = [:]
        /// Take id to its text.
        var texts: [String: String] = [:]
        /// Seen by the visit and no longer placed, the first noticed first.
        var gone: [String] = []
    }

    /// `touched`: what the visit's own acts named, the latest last. `before` is brought level.
    static func read(
        _ db: Database, note: String, touched: [String], before: inout Before
    ) throws -> MeasuringRowsReading {
        let slots = try Queries.renderPost(db, containerID: note)
        let order = slots.map(\.blockID)
        let isPlaced = Set(order)
        let isFirst = before.order.isEmpty
        let differs = isFirst ? [] : slots.filter { slot in
            let take = before.shown[slot.blockID]
            return take != slot.variantID || take.flatMap { before.texts[$0] } != slot.text
        }.map(\.blockID)

        var gone = before.gone.filter { !isPlaced.contains($0) }
        for id in before.order + touched where !isPlaced.contains(id) && !gone.contains(id) { gone.append(id) }

        let choice = places(
            told: differs.filter { !touched.contains($0) } + touched, gone: gone, of: order, before: before.order)
        let isLong = order.count > MeasuringMap.longestWhole
        let told = choice.places.map { order[$0] }
        let fans = try takes(of: told, db)
        var rows = slots.count

        let shown = Dictionary(
            slots.compactMap { slot in slot.variantID.map { (slot.blockID, $0) } }, uniquingKeysWith: { first, _ in first })
        let blocks = choice.places.map { at -> Block in
            let fan = fans[order[at]] ?? []
            rows += fan.count
            return Block(place: at + 1, id: MeasuringAct.short(order[at]), takes: fan.map { row in
                Take(
                    id: MeasuringAct.short(row.id), isShown: row.id == shown[order[at]], isArchived: row.isArchived,
                    isLocked: row.isLocked, label: row.label,
                    text: MeasuringTold(row.text, against: before.texts[row.id], onALongNote: isLong),
                    commits: row.commits, quietCommits: row.quietCommits)
            })
        }
        let isTold = Set(choice.places)
        let rest = slots.indices.filter { !isTold.contains($0) }
        let whereabouts = try gone.suffix(MeasuringMap.longestWhole).map { id in
            (id: MeasuringAct.short(id), how: try self.whereabouts(of: id, db))
        }
        rows += whereabouts.count
        let commits = try Int.fetchOne(db, sql: """
            SELECT COUNT(*) FROM container_block cb
            JOIN variant v ON v.block_id = cb.block_id AND v.deleted_at IS NULL
            JOIN commit_point c ON c.variant_id = v.id
            WHERE cb.container_id = ? AND cb.deleted_at IS NULL
            """, arguments: [note]) ?? 0

        before.order = order
        before.shown = shown
        for slot in slots { if let take = slot.variantID { before.texts[take] = slot.text } }
        for row in fans.values.joined() { before.texts[row.id] = row.text }
        before.gone = gone
        return MeasuringRowsReading(
            placed: order.count, blocks: blocks, leftOut: choice.leftOut,
            rest: rest.isEmpty ? nil : checksum(of: rest.map { slots[$0] }), gone: whereabouts, goneInAll: gone.count,
            commits: commits, rows: rows)
    }

    /// Which of the placed blocks are told: all of a short note's; of a long one's the last `longestWhole` the reading
    /// concerns, with a neighbour on each side, and the two that now stand beside a gap.
    static func places(
        told concerned: [String], gone: [String], of placed: [String], before: [String]
    ) -> (places: [Int], leftOut: Int) {
        let most = MeasuringMap.longestWhole
        guard placed.count > most else { return (Array(placed.indices), 0) }
        let place = Dictionary(placed.enumerated().map { ($0.element, $0.offset) }, uniquingKeysWith: { first, _ in first })
        let centres = concerned.compactMap { place[$0] }
        var told = Set(centres.suffix(most).flatMap { [$0 - 1, $0, $0 + 1] })
        for id in gone.suffix(most) {
            guard let stood = before.firstIndex(of: id) else { continue }
            if let above = before[..<stood].last(where: { place[$0] != nil }) { told.insert(place[above] ?? 0) }
            if let below = before[stood...].first(where: { place[$0] != nil }) { told.insert(place[below] ?? 0) }
        }
        return (told.filter { placed.indices.contains($0) }.sorted(), max(0, centres.count - most))
    }

    // MARK: The rows

    private struct TakeRow {
        let id: String
        let text: String
        let isArchived: Bool
        let isLocked: Bool
        let label: String?
        let commits: Int
        let quietCommits: Int
    }

    /// Every take of these blocks that is not deleted, in the fan's order.
    private static func takes(of blocks: [String], _ db: Database) throws -> [String: [TakeRow]] {
        guard !blocks.isEmpty else { return [:] }
        let marks = databaseQuestionMarks(count: blocks.count)
        let rows = try Row.fetchAll(db, sql: """
            SELECT v.id, v.block_id, v.working_text, v.status, v.locked, v.label,
              (SELECT COUNT(*) FROM commit_point c WHERE c.variant_id = v.id) AS commits,
              (SELECT COUNT(*) FROM commit_point c WHERE c.variant_id = v.id AND c.kind = 'auto') AS quiet
            FROM variant v
            WHERE v.deleted_at IS NULL AND v.block_id IN (\(marks))
            ORDER BY v.fan_position, v.id
            """, arguments: StatementArguments(blocks))
        return Dictionary(grouping: rows) { $0["block_id"] as String }.mapValues { fan in
            fan.map { row in
                TakeRow(
                    id: row["id"], text: row["working_text"], isArchived: row["status"] as String == "archived",
                    isLocked: row["locked"], label: row["label"], commits: row["commits"], quietCommits: row["quiet"])
            }
        }
    }

    private static func whereabouts(of block: String, _ db: Database) throws -> Gone {
        guard let row = try Row.fetchOne(db, sql: """
            SELECT b.deleted_at IS NOT NULL AS is_deleted,
              EXISTS (SELECT 1 FROM container_block cb WHERE cb.block_id = b.id AND cb.deleted_at IS NULL) AS is_placed
            FROM block b WHERE b.id = ?
            """, arguments: [block]) else { return .noRow }
        if row["is_deleted"] { return .deleted }
        return row["is_placed"] ? .inAnotherNote : .placedNowhere
    }

    private static func checksum(of slots: [Queries.RenderedBlock]) -> String {
        var hash = SHA256()
        for slot in slots {
            for part in [slot.blockID, slot.variantID ?? "", slot.text ?? ""] {
                hash.update(data: Data(part.utf8))
                hash.update(data: Data([0]))
            }
        }
        return hash.finalize().prefix(4).map { String(format: "%02x", $0) }.joined()
    }
}

// MARK: - The lines

/// Why the record asks the library for nothing for a while. Each has a beginning and an end of its own, and what falls due
/// goes on when neither stands (`MeasuringRecord.quiet`).
nonisolated enum MeasuringQuiet: Equatable, Sendable {
    /// The app is put away.
    case away
    /// This build's own hold keeps the library's writer (`MeasuringHold`): what this build asked for meanwhile would be
    /// part of the scene the hold is made for.
    case heldWriter

    var words: String {
        switch self {
        case .away: "the app is away, so nothing is read before it is back"
        case .heldWriter: "a held writer, not sync, stands, so nothing is read before it is let go"
        }
    }
}

/// The readings that fell due meanwhile, where one stands for them all.
nonisolated struct MeasuringRowsWaited: Equatable, Sendable {
    /// What ended last, and so let the one be asked for.
    let until: MeasuringQuiet
    /// How many fell due while the app was away, and how many under a held writer.
    var away = 0
    var held = 0

    var words: String {
        var due: [String] = []
        if away > 0 { due.append("\(away) that fell due while \(until == .away ? "it" : "the app") was away") }
        if held > 0 {
            due.append("\(held) that fell due while \(until == .heldWriter ? "it" : "a held writer, not sync,") stood")
        }
        let end = switch until {
        case .away: "the app came back"
        case .heldWriter: "a held writer, not sync, was let go"
        }
        return "read as \(end), for \(due.joined(separator: " and "))"
    }
}

/// The moment a reading belongs to.
nonisolated enum MeasuringRowsMoment: Equatable, Sendable {
    /// `editorHasRead`: the editor had taken its own first reading in; false where the visit ended without one.
    case opening(editorHasRead: Bool)
    /// `unsaved`: how many takes were typed in again by then.
    case saved(unsaved: Int)
    case act
    case left

    func words(visit: Int) -> String {
        switch self {
        case .opening: "visit \(visit), as the note opened"
        case .saved(unsaved: 0): "visit \(visit), with every save landed"
        case .saved(let unsaved): "visit \(visit), with every save landed and \(unsaved) unsaved again by then"
        case .act: "visit \(visit), with an act's render done"
        case .left: "after visit \(visit) was left"
        }
    }

    /// What the reading's line says at its end, where the moment's name does not say it all.
    var aside: String? {
        switch self {
        case .opening(editorHasRead: true):
            "asked for once the editor had its own first reading: the library as it stood just after the opening"
        case .opening(editorHasRead: false): "asked for as the visit ended: the editor had taken no reading in"
        case .saved, .act, .left: nil
        }
    }
}

nonisolated struct MeasuringRowsRead: Sendable {
    let visit: Int
    let moment: MeasuringRowsMoment
    /// What this one stands for; nil when it did not wait.
    let waited: MeasuringRowsWaited?
    let took: UInt64
    /// nil when the library gave no reader, or the reading failed.
    let reading: MeasuringRowsReading?

    /// The first line's words, then one line for each block.
    var lines: [String] {
        var cells = [moment.words(visit: visit)]
        if let waited { cells.append(waited.words) }
        let answered = "answered \(MeasuringWords.milliseconds(took)) ms after the asking"
        let aside = moment.aside.map { [$0] } ?? []
        guard let reading else {
            return [(cells + ["NOT READ: the library gave no answer", answered] + aside).joined(separator: " · ")]
        }
        cells += ["\(reading.placed) \(reading.placed == 1 ? "block" : "blocks") placed", "commits \(reading.commits)",
            "\(reading.rows) rows fetched", answered] + aside
        var lines = [cells.joined(separator: " · ")]
        lines += reading.blocks.map { block in
            let takes = block.takes.isEmpty ? "no take" : block.takes.map(\.words).joined(separator: " | ")
            return "    \(block.place) \(block.id): \(takes)"
        }
        if reading.leftOut > 0 { lines.append("    \(reading.leftOut) more that changed are not told") }
        if let rest = reading.rest {
            lines.append("    the other \(reading.placed - reading.blocks.count): checksum \(rest)")
        }
        if reading.goneInAll > 0 {
            let more = reading.goneInAll > reading.gone.count ? ", and \(reading.goneInAll - reading.gone.count) before them" : ""
            lines.append("    seen in this visit and no longer placed: "
                + reading.gone.map { "\($0.id) \($0.how.words)" }.joined(separator: ", ") + more)
        }
        return lines
    }
}

nonisolated extension MeasuringRowsReading.Take {
    var words: String {
        var cells = ["\(isShown ? "shown " : "")\(isArchived ? "archived " : "")\(isLocked ? "locked " : "")\(id)"]
        if let label { cells.append("labelled \(label.debugDescription)") }
        cells.append(text.words)
        if commits > 0 { cells.append("commits \(commits), quiet \(quietCommits)") }
        return cells.joined(separator: ", ")
    }
}

nonisolated extension MeasuringRowsReading.Gone {
    var words: String {
        switch self {
        case .deleted: "deleted"
        case .placedNowhere: "kept, and placed nowhere"
        case .inAnotherNote: "in another note"
        case .noRow: "with no row"
        }
    }
}

// MARK: - The reader

/// The readings of one visit, one after another. Held by the visit, then by the record until the leaving's own is asked.
@MainActor
final class MeasuringRowsReader {
    private let visit: Int
    private let note: String
    /// When the visit opened: its lines are timed from there, the one after its end too.
    private let opened: UInt64
    private let database: AppDatabase
    private let clock: @Sendable () -> UInt64
    /// It says whether anything may be asked of the library, and keeps a reader that waits until it may.
    private weak var record: MeasuringRecord?
    private let file: MeasuringRecordFile

    private var before = MeasuringRowsReading.Before()
    private var touched: [String] = []
    private var underWay: Task<Void, Never>?
    /// What fell due while nothing was asked of the library, and what of it fell due under which of the two.
    private var waiting: [(moment: MeasuringRowsMoment, during: MeasuringQuiet)] = []
    /// The main thread's part of the readings.
    private(set) var spent: UInt64 = 0

    init(visit: Int, opened: UInt64, note: String, database: AppDatabase, record: MeasuringRecord) {
        self.visit = visit
        self.opened = opened
        self.note = note
        self.database = database
        self.record = record
        clock = record.clock
        file = record.file
    }

    private func tell(_ event: MeasuringEvent, _ at: UInt64) {
        file.append(MeasuringRecordEntry(at: at - opened, event: event))
        record?.writeIfAway()
    }

    /// Blocks the visit saves, makes, or hands to an act.
    func touch(_ blocks: [String]) {
        touched.removeAll(where: blocks.contains)
        touched += blocks
    }

    func read(_ moment: MeasuringRowsMoment) { ask(moment, nil) }

    /// The library may be asked again: one reading stands for all that fell due meanwhile, at the last one's moment.
    func goOn(after ended: MeasuringQuiet) {
        guard let last = waiting.last else { return }
        let held = waiting.count(where: { $0.during == .heldWriter })
        let waited = MeasuringRowsWaited(until: ended, away: waiting.count - held, held: held)
        waiting = []
        ask(last.moment, waited)
    }

    private func ask(_ moment: MeasuringRowsMoment, _ waited: MeasuringRowsWaited?) {
        let asked = clock()
        defer { spent += clock() - asked }
        if let quiet = record?.quiet { return wait(moment, quiet) }
        // At the class the reading's own work runs at in the pool. A lower one would hold the pool's reader for as long as
        // this task waits for a thread between two steps, on a phone that is busy with the note.
        underWay = Task.detached(priority: .userInitiated) { [previous = underWay, database, note, clock] in
            await previous?.value
            guard let begun = await self.begins(moment) else { return }
            let read = try? await database.read { db -> (reading: MeasuringRowsReading, before: MeasuringRowsReading.Before) in
                var before = begun.before
                let reading = try MeasuringRowsReading.read(db, note: note, touched: begun.touched, before: &before)
                return (reading: reading, before: before)
            }
            let answered = clock()
            await self.answered(moment, waited, asked: asked, answered, read?.reading, read?.before)
        }
    }

    /// The reading's turn has come; nil where nothing may be asked any more since it began to wait for the one before it.
    private func begins(_ moment: MeasuringRowsMoment) -> (touched: [String], before: MeasuringRowsReading.Before)? {
        if let quiet = record?.quiet {
            wait(moment, quiet)
            return nil
        }
        return (touched, before)
    }

    private func answered(
        _ moment: MeasuringRowsMoment, _ waited: MeasuringRowsWaited?, asked: UInt64, _ answered: UInt64,
        _ reading: MeasuringRowsReading?, _ now: MeasuringRowsReading.Before?
    ) {
        let began = clock()
        if let now { before = now }
        tell(.rows(MeasuringRowsRead(
            visit: visit, moment: moment, waited: waited, took: answered - asked, reading: reading)), asked)
        spent += clock() - began
    }

    private func wait(_ moment: MeasuringRowsMoment, _ quiet: MeasuringQuiet) {
        waiting.append((moment, quiet))
        record?.owes(self)
        tell(.rowsWait(visit: visit, moment, quiet), clock())
    }

    /// Every reading asked for so far is written. Closing every visit waits for it, as each Reset does, so that no reading
    /// lands behind it.
    func allAnswered() async { await underWay?.value }
}

#endif
