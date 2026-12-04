import CSQLiteMemoryStatistics
import GRDB
import os

/// SQLite's memory statistics are off for the whole process: `CSQLiteMemoryStatistics`'s
/// load-time constructor calls `sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0)` before any
/// connection opens, because with them on every SQLite allocation in the process runs inside
/// one global mutex, and nothing reads them (VX-941). This is the one place that reads what
/// that call answered.
enum SQLiteMemoryStatistics {
    /// The code the load-time call returned, recorded when the image loaded.
    static var configCode: Int32 { variorum_sqlite_memstatus_config_rc() }

    /// nil when the call took (statistics off); otherwise one sentence naming the code and
    /// what it means. Every failure leaves the statistics on, the library's default.
    static func problem(forConfigCode code: Int32) -> String? {
        let call = "sqlite3_config(SQLITE_CONFIG_MEMSTATUS, 0)"
        switch code {
        case ResultCode.SQLITE_OK.rawValue:
            return nil
        case ResultCode.SQLITE_MISUSE.rawValue:
            return "SQLite's memory statistics stay on: \(call) returned \(code) (SQLITE_MISUSE) — "
                + "the library had initialized before the core library loaded"
        case VARIORUM_SQLITE_MEMSTATUS_NOT_ASKED:
            return "SQLite's memory statistics stay on: \(call) recorded \(code) — "
                + "the load-time constructor never made the call"
        default:
            return "SQLite's memory statistics stay on: \(call) returned \(code), an unexpected code"
        }
    }

    /// Runs once per process, at the first `AppDatabase`. The code was fixed when the image
    /// loaded and nothing afterwards changes it, so this is a report and never a gate: a
    /// failed call leaves the statistics on and every open proceeds. The DEBUG assertion is
    /// the standing guard that each app's own link still carries the constructor.
    static let checkedOnce: Void = {
        guard let problem = problem(forConfigCode: configCode) else { return }
        log.error("\(problem, privacy: .public)")
        assertionFailure(problem)
    }()

    private static let log = Logger(subsystem: "io.lduarte.Variorum", category: "database")
}
