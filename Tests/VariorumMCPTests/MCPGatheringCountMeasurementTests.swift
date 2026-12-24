import Darwin
import Dependencies
import Foundation
import GRDB
import SQLCipher
import Testing

@testable import VariorumCore
@testable import VariorumMCP

// VX-1137 — WHAT ONE `list_books` CALL SPENDS TO COUNT ITS GATHERINGS' NOTES
// (`notes/plans/vx-1169-execution-plan.md` §10, the count's record). A MEASUREMENT, never
// a pin, off in every ordinary run (a disabled suite still counts in "N tests": read the
// skipped lines):
//
//   VARIORUM_GATHERING_COUNT_MEASURE=1 swift test --filter MCPGatheringCountMeasurementTests
//
// One line per shape and part, `COUNT|shape|part|…`. The counters are SQLite's own over
// the statements the part ran (a loaded machine cannot move them): how many ran, their VM
// instructions, how many sorted, the rows they returned, those rows' columns and the text
// in them. `cpu` is the process's retired instructions (SQLite and Swift together; the
// least of `runs`, with the most beside it), read with the counters off. `ms` is wall time
// and depends on what else the machine is doing.
//
// The parts, each over every gathering the call lists:
//
//   the whole call      `list_books`, as the wire calls it
//   the counts          `readableGatheringNoteCount`, each gathering
//   …the assembly       the count's first half: `assembleReading`
//   …the facts          its second: `mcpNoteFacts` over those ids
//   membership alone    `gatheringMembership`'s conditions selecting ids and nothing else,
//                       in no order: the least a count reading that function costs
//   …its tags first     the same conditions, each tag term's joins held in their written
//                       order (`CROSS JOIN`), so a note's own tags drive the term in
//                       place of the wing's every tag; the same ids

private let measuring = ProcessInfo.processInfo.environment["VARIORUM_GATHERING_COUNT_MEASURE"] == "1"

/// What SQLite did for one part.
private final class Work {
    var statements = 0, steps = 0, sorts = 0, rows = 0, cells = 0, textBytes = 0
    /// VM instructions and runs by statement text.
    var byText: [String: (runs: Int, steps: Int, rows: Int)] = [:]
}

/// Runs `body` on the store's one connection with SQLite's own counters on.
private func counted(_ db: AppDatabase, _ body: () throws -> Void) throws -> Work {
    let work = Work()
    let context = Unmanaged.passRetained(work)
    defer { context.release() }
    try db.read { database in
        _ = sqlite3_trace_v2(
            database.sqliteConnection, UInt32(SQLITE_TRACE_PROFILE | SQLITE_TRACE_ROW),
            { event, context, statement, _ in
                guard let context, let statement else { return 0 }
                let work = Unmanaged<Work>.fromOpaque(context).takeUnretainedValue()
                let ran = OpaquePointer(statement)
                let text = String(cString: sqlite3_sql(ran))
                if event == UInt32(SQLITE_TRACE_ROW) {
                    work.rows += 1
                    work.byText[text, default: (0, 0, 0)].rows += 1
                    for column in 0..<sqlite3_column_count(ran) {
                        work.cells += 1
                        guard sqlite3_column_type(ran, column) == SQLITE_TEXT else { continue }
                        work.textBytes += Int(sqlite3_column_bytes(ran, column))
                    }
                } else {
                    let steps = Int(sqlite3_stmt_status(ran, SQLITE_STMTSTATUS_VM_STEP, 1))
                    work.statements += 1
                    work.steps += steps
                    work.sorts += Int(sqlite3_stmt_status(ran, SQLITE_STMTSTATUS_SORT, 1))
                    work.byText[text, default: (0, 0, 0)].runs += 1
                    work.byText[text, default: (0, 0, 0)].steps += steps
                }
                return 0
            }, context.toOpaque())
    }
    try body()
    try db.read { database in
        _ = sqlite3_trace_v2(database.sqliteConnection, 0, nil, nil)
    }
    return work
}

/// The process's retired instructions so far.
private func retiredInstructions() -> UInt64 {
    var usage = rusage_info_v4()
    withUnsafeMutablePointer(to: &usage) { pointer in
        pointer.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) {
            _ = proc_pid_rusage(getpid(), RUSAGE_INFO_V4, $0)
        }
    }
    return usage.ri_instructions
}

private struct Shape: CustomStringConvertible {
    let gatherings: Int, members: Int, notes: Int
    /// Tags of the wing that no note wears, beside the ones the fixture uses.
    var unwornTags = 0
    var laned = false
    /// Each gathering shared by its own grant, in place of the wing's.
    var grantedOneByOne = false

    var description: String {
        "\(gatherings) x \(members) of \(notes) notes"
            + (unwornTags > 0 ? ", \(unwornTags) more tags in the wing" : "")
            + (laned ? ", three lanes each" : "") + (grantedOneByOne ? ", each on its own grant" : "")
    }
}

@Suite("VX-1137 — what list_books spends to count its gatherings' notes (measurement, gated)",
       .enabled(if: measuring), .serialized)
struct MCPGatheringCountMeasurementTests {
    private static let runs = 2
    private static let client = "claude-code"

    /// `notes` living notes in Home, each titled, dated and wearing a tag no rule names;
    /// `gatherings` gatherings of one tag each, `members` consecutive notes wearing it.
    private func store(_ shape: Shape) throws -> (db: AppDatabase, operations: Operations, gatherings: [String]) {
        let db = try AppDatabase.inMemory()
        return try withDependencies {
            $0.database = db
            $0.uuid = .incrementing
            $0.date = .constant(ServerHarness.worldNow)
            $0.withRandomNumberGenerator = WithRandomNumberGenerator(HarnessSeededGenerator(seed: 1137))
        } operation: {
            let ops = Operations(undoStack: nil)
            let plain = try ops.createTag(name: "plain").id
            let lanes = try ["one", "two", "three"].map { try ops.createTag(name: $0).id }
            let tags = try (0..<shape.gatherings).map { try ops.createTag(name: "gathered \($0)").id }
            for index in 0..<shape.unwornTags { _ = try ops.createTag(name: "unworn \(index)") }
            let gatherings = try tags.enumerated().map { index, tag in
                try ops.createReading(
                    name: "Gathering \(index)", kind: .gathering, querySpec: try RuleGrammar.encode(.tag(tag)),
                    lanes: shape.laned ? lanes.map { .init(name: nil, rule: .tag($0)) } : []).id
            }
            try db.write { db in
                try db.execute(sql: "INSERT INTO _sync_applying VALUES (1)")
                let note = try db.makeStatement(sql: """
                    INSERT INTO container (id, kind, title, entry_date, last_touched_at, created_at, updated_at)
                    VALUES (?, 'post', ?, ?, ?, ?, ?)
                    """)
                let wears = try db.makeStatement(sql: """
                    INSERT INTO post_tag (id, tag_id, post_id, created_at) VALUES (?, ?, ?, ?)
                    """)
                func noteID(_ index: Int) -> String { String(format: "note-%031d", index) }
                func tag(_ index: Int, _ tag: String) throws {
                    try wears.execute(arguments: ["\(noteID(index))-\(tag)", tag, noteID(index), "2026-06-01T00:00:00.000Z"])
                }
                for index in 0..<shape.notes {
                    // Stamps out of insertion order, so the assembly's sort has work to do.
                    let shuffled = (index * 7_919) % shape.notes
                    let stamp = String(format: "2026-05-%02dT%02d:%02d:%02d.000Z", 1 + shuffled / 86_400,
                                       shuffled / 3_600 % 24, shuffled / 60 % 60, shuffled % 60)
                    try note.execute(arguments: [
                        noteID(index), "A note of some length, number \(index)", String(stamp.prefix(10)), stamp, stamp, stamp,
                    ])
                    try tag(index, plain)
                    try tag(index, lanes[index % lanes.count])
                }
                for (gathering, wanted) in tags.enumerated() {
                    for member in 0..<shape.members {
                        try tag((gathering * shape.members + member) % shape.notes, wanted)
                    }
                }
                try db.execute(sql: "DELETE FROM _sync_applying")
            }
            let client = try ops.recordMCPContact(name: Self.client, version: nil).id
            let specs: [Operations.MCPGrantSpec] = shape.grantedOneByOne
                ? gatherings.map { .init(rung: .read, scopeKind: .gathering, scopeID: $0, duration: .always) }
                : [.init(rung: .read, scopeKind: .wing, scopeID: "", duration: .always)]
            _ = try ops.approveMCPClient(client, granting: specs[0])
            for spec in specs.dropFirst() { _ = try ops.grantMCPAccess(client, spec) }
            return (db, ops, gatherings)
        }
    }

    private func measure(
        _ shape: Shape, _ part: String, _ db: AppDatabase, _ body: @escaping () throws -> Void
    ) throws -> Work {
        let work = try counted(db, body)  // the statements prepared too, for the timed runs
        var cpu: [UInt64] = [], times: [Double] = []
        let clock = ContinuousClock()
        for _ in 0..<Self.runs {
            let before = retiredInstructions(), start = clock.now
            try body()
            let spent = clock.now - start
            cpu.append(retiredInstructions() - before)
            times.append(Double(spent.components.seconds) * 1000 + Double(spent.components.attoseconds) / 1e15)
        }
        cpu.sort()
        times.sort()
        func millions(_ count: UInt64) -> String { String(format: "%.1f", Double(count) / 1_000_000) }
        print("COUNT|\(shape)|\(part)|statements \(work.statements)|vm \(work.steps)|sorts \(work.sorts)"
              + "|rows \(work.rows)|cells \(work.cells)|text bytes \(work.textBytes)"
              + "|cpu \(millions(cpu[0]))M (most \(millions(cpu[cpu.count - 1]))M)"
              + "|ms \(String(format: "%.1f", times[times.count / 2])), indicative only")
        return work
    }

    @Test(arguments: [
        Shape(gatherings: 20, members: 200, notes: 4_000),
        Shape(gatherings: 20, members: 200, notes: 4_000, unwornTags: 300),
        Shape(gatherings: 20, members: 200, notes: 4_000, laned: true),
        Shape(gatherings: 20, members: 200, notes: 4_000, grantedOneByOne: true),
        Shape(gatherings: 50, members: 1_000, notes: 10_000),
    ])
    private func whatTheCountsCost(_ shape: Shape) throws {
        let (db, operations, gatherings) = try store(shape)
        let tools = MCPReadTools(database: db, operations: operations)

        let whole = try measure(shape, "the whole call", db) {
            let answer = tools.call("list_books", arguments: nil, clientName: Self.client)
            let counted = answer.text.components(separatedBy: #""notes":\#(shape.members)"#).count - 1
            #expect(!answer.isError && counted == shape.gatherings, "every gathering listed with its count")
        }
        let standing = try db.read { try MCPGrantAuthority.standing($0, clientName: Self.client) }
        _ = try measure(shape, "the counts", db) {
            try db.read { database in
                for id in gatherings {
                    let count = try MCPReadTools.readableGatheringNoteCount(database, gatheringID: id, standing: standing)
                    #expect(count == shape.members)
                }
            }
        }
        var assembled: [String: [String]] = [:]
        _ = try measure(shape, "…the assembly", db) {
            try db.read { database in
                for id in gatherings { assembled[id] = try Queries.assembleReading(database, readingID: id).map(\.postID) }
            }
        }
        _ = try measure(shape, "…the facts", db) {
            try db.read { database in
                for id in gatherings {
                    let facts = try Queries.mcpNoteFacts(database, noteIDs: assembled[id] ?? [])
                    #expect(facts.count == shape.members)
                }
            }
        }
        for (part, tagsFirst) in [("membership alone", false), ("…its tags first", true)] {
            var selected: [String: [String]] = [:]
            _ = try measure(shape, part, db) {
                try db.read { database in
                    for id in gatherings {
                        let (sql, arguments) = try Self.members(database, id, tagsFirst: tagsFirst)
                        selected[id] = try String.fetchAll(database, sql: sql, arguments: arguments)
                    }
                }
            }
            #expect(selected.mapValues(Set.init) == assembled.mapValues(Set.init), "\(part): the assembly's members")
        }
        // The whole call's statements, dearest first.
        for (text, spent) in whole.byText.sorted(by: { $0.value.steps > $1.value.steps }).prefix(8) {
            let said = text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            print("COUNT|\(shape)|statement|runs \(spent.runs)|vm \(spent.steps)|rows \(spent.rows)|\(said.prefix(150))")
        }
        for tagsFirst in [false, true] {
            let plan = try db.read { database in
                let (sql, arguments) = try Self.members(database, gatherings[0], tagsFirst: tagsFirst)
                return try Row.fetchAll(database, sql: "EXPLAIN QUERY PLAN \(sql)", arguments: arguments)
                    .map { ($0["detail"] as String?) ?? "" }
            }
            print("COUNT|\(shape)|plan\(tagsFirst ? ", its tags first" : "")|\(plan.joined(separator: " / "))")
        }
    }

    /// The ids `gatheringMembership`'s conditions select, and nothing else.
    private static func members(
        _ db: Database, _ gatheringID: String, tagsFirst: Bool
    ) throws -> (sql: String, arguments: StatementArguments) {
        let reading = try #require(try Reading.fetchOne(db, key: gatheringID))
        let membership = try #require(try Queries.gatheringMembership(db, reading))
        var conditions = membership.conditions.joined(separator: " AND ")
        if tagsFirst {
            conditions = conditions.replacingOccurrences(of: "JOIN tag applied ON", with: "CROSS JOIN tag applied ON")
        }
        return ("SELECT c.id FROM container c WHERE \(conditions)", StatementArguments(membership.arguments))
    }
}
