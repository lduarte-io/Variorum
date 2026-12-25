import Foundation
import GRDB
import SQLCipher

@testable import VariorumCore

/// **What SQLite did for one piece of work**, by its own counters over the statements the
/// piece ran on the store's one connection (an in-memory store): a count a loaded machine
/// cannot move.
final class StatementWork {
    /// Statements run, their VM instructions, how many sorted, the rows they returned,
    /// those rows' columns and the text in them.
    var statements = 0, steps = 0, sorts = 0, rows = 0, cells = 0, textBytes = 0
    /// The same by statement text.
    var byText: [String: (runs: Int, steps: Int, rows: Int)] = [:]

    /// How many times a statement whose text holds `fragment` ran.
    func runs(of fragment: String) -> Int {
        byText.reduce(0) { $0 + ($1.key.contains(fragment) ? $1.value.runs : 0) }
    }

    static func of(_ db: AppDatabase, _ body: () throws -> Void) throws -> StatementWork {
        let work = StatementWork()
        let context = Unmanaged.passRetained(work)
        defer { context.release() }
        try db.read { database in
            _ = sqlite3_trace_v2(
                database.sqliteConnection, UInt32(SQLITE_TRACE_PROFILE | SQLITE_TRACE_ROW),
                { event, context, statement, _ in
                    guard let context, let statement else { return 0 }
                    let work = Unmanaged<StatementWork>.fromOpaque(context).takeUnretainedValue()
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
        defer { try? db.read { _ = sqlite3_trace_v2($0.sqliteConnection, 0, nil, nil) } }
        try body()
        return work
    }
}
