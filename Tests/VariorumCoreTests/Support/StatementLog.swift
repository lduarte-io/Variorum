import Foundation
import GRDB

@testable import VariorumCore

/// Every statement a connection ran, with its bound values inlined (`expandedSQL`). The trace closure is
/// `@Sendable`, hence the lock.
final class StatementLog: @unchecked Sendable {
    private let lock = NSLock()
    private var statements: [String] = []
    func append(_ sql: String) { lock.withLock { statements.append(sql) } }
    var all: [String] { lock.withLock { statements } }

    /// Makes this log the connection's statement trace, replacing any trace it had.
    func record(_ db: Database) {
        db.trace { event in
            if case .statement(let statement) = event { self.append(statement.expandedSQL) }
        }
    }
}

/// Logs every statement the store runs from here on. The in-memory store is ONE `DatabaseQueue`
/// connection, so a trace registered on it sees every statement its reads and writes run.
func traceStatements(_ db: AppDatabase) throws -> StatementLog {
    let log = StatementLog()
    try db.write { log.record($0) }
    return log
}
